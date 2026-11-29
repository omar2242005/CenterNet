// اختبارات Rules طلبات التسجيل في المجموعات (بند 7): centers/{c}/groupRequests/{studentId_groupId}.
// الطالب/ولي الأمر المربوط يطلب ويلغي، والأدمن بس يقبل (مع التسجيل الفعلي في نفس الـ Batch) أو يرفض.
// التشغيل:  cd firebase/rules-test && npm test   (محتاج Java للـ Emulator)

const { describe, it, before, after, beforeEach } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const {
  doc, collection, query, where, getDoc, getDocs, setDoc, updateDoc, deleteDoc,
  writeBatch, arrayUnion, Timestamp, serverTimestamp,
} = require('firebase/firestore');

const A = 'centerA';
const B = 'centerB';
const GRADE = 'الصف الثالث الثانوي';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const asAnon = () => env.unauthenticatedContext().firestore();

const reqRef = (db, id) => doc(db, `centers/${A}/groupRequests/${id}`);
const reqsCol = (db) => collection(db, `centers/${A}/groupRequests`);
const studentRef = (db, id) => doc(db, `centers/${A}/students/${id}`);
const groupRef = (db, id) => doc(db, `centers/${A}/groups/${id}`);

// طلب جديد صحيح: st1 (أحمد علي) في g1 (فيزياء) بحساب الطالب.
const reqData = (over = {}) => ({
  centerId: A, studentId: 'st1', groupId: 'g1',
  studentName: 'أحمد علي', groupName: 'فيزياء',
  requestedBy: 'studentU', status: 'pending', createdAt: serverTimestamp(),
  ...over,
});
const newReq = (over) => reqData(over);

const studentDoc = (over = {}) => ({
  centerId: A, studentNo: 1, fullName: 'أحمد علي', searchKey: 'احمد علي',
  phone: '01000000000', grade: GRADE, groupIds: [], status: 'active',
  createdBy: 'adminA', ...over,
});

const groupDoc = (name, over = {}) => ({
  centerId: A, name, subject: 'مادة', grade: GRADE, teacherId: 'teacherA',
  assistantIds: [], room: '', monthlyFee: 0, slots: [], studentIds: [],
  status: 'active', createdBy: 'adminA', ...over,
});

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (p, data) => setDoc(doc(db, p), data);
    const now = Timestamp.now();

    await put(`centers/${A}`, { name: 'مركز النور', year: 2026, createdBy: 'adminA', lateAfterMinutes: 15 });
    await put(`centers/${A}/members/adminA`, { role: 'admin', name: 'Admin A', active: true, createdBy: 'adminA' });
    await put(`centers/${A}/members/teacherA`, { role: 'teacher', name: 'Teacher A', active: true, createdBy: 'teacherA' });
    await put(`centers/${B}`, { name: 'مركز تاني', year: 2026, createdBy: 'adminB', lateAfterMinutes: 15 });
    await put(`centers/${B}/members/adminB`, { role: 'admin', name: 'Admin B', active: true, createdBy: 'adminB' });

    await put(`centers/${A}/groups/g1`, groupDoc('فيزياء'));
    await put(`centers/${A}/groups/g2`, groupDoc('كيمياء'));
    await put(`centers/${A}/groups/gArch`, groupDoc('قديمة', { status: 'archived' }));
    await put(`centers/${A}/groups/gOther`, groupDoc('أولى ثانوي', { grade: 'الصف الأول الثانوي' }));
    await put(`centers/${A}/groups/gNoGrade`, groupDoc('من غير صف', { grade: '' }));

    await put(`centers/${A}/students/st1`, studentDoc());
    await put(`centers/${A}/students/st2`, studentDoc({ studentNo: 2, fullName: 'سارة' }));
    await put(`centers/${A}/students/stNoGrade`, studentDoc({ studentNo: 3, fullName: 'من غير صف', grade: '' }));
    await put(`centers/${A}/students/stIn`, studentDoc({ studentNo: 4, fullName: 'مسجل', groupIds: ['g1'] }));
    await put(`centers/${A}/students/stArch`, studentDoc({ studentNo: 5, fullName: 'مؤرشف', status: 'archived' }));

    const link = (uid, sid, kind, status) => put(`centers/${A}/studentLinks/${uid}_${sid}`, {
      centerId: A, uid, studentId: sid, kind, status, createdBy: uid,
    });
    await link('studentU', 'st1', 'student', 'active');
    await link('guardianU', 'st1', 'guardian', 'active');
    await link('oldU', 'st1', 'guardian', 'unlinked');
    await link('otherU', 'st2', 'student', 'active');
    await link('noGradeU', 'stNoGrade', 'student', 'active');
    await link('inU', 'stIn', 'student', 'active');
    await link('archU', 'stArch', 'student', 'active');

    // طلب معلّق موجود (st1 → g2) لاختبارات القراءة والقبول والإلغاء.
    await put(`centers/${A}/groupRequests/st1_g2`, reqData({
      groupId: 'g2', groupName: 'كيمياء', createdAt: now,
    }));
  });
}

// حالة موجودة بدل المعلّق: rejected / cancelled / approved.
async function putExisting(id, over) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `centers/${A}/groupRequests/${id}`),
      reqData({ createdAt: Timestamp.now(), ...over }));
  });
}

// قبول كامل: الطلب + تسجيل الطالب + تسجيل في المجموعة في Batch واحد.
function approveBatch(db, { sid = 'st1', gid = 'g2', enrollStudent = true, enrollGroup = true, over = {} } = {}) {
  const b = writeBatch(db);
  b.update(reqRef(db, `${sid}_${gid}`), {
    status: 'approved', decidedBy: 'adminA', decidedAt: serverTimestamp(), ...over,
  });
  if (enrollStudent) b.update(studentRef(db, sid), { groupIds: arrayUnion(gid) });
  if (enrollGroup) b.update(groupRef(db, gid), { studentIds: arrayUnion(sid) });
  return b;
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-centernet',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed();
});

describe('groupRequests — الإنشاء', () => {
  it('الطالب المربوط يطلب مجموعة من صفه', async () => {
    await assertSucceeds(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq()));
  });

  it('ولي الأمر المربوط يطلب لابنه', async () => {
    await assertSucceeds(setDoc(reqRef(as('guardianU'), 'st1_g1'), newReq({ requestedBy: 'guardianU' })));
  });

  it('مجهول، ربط متفك، حساب مربوط بطالب تاني، وأدمن من غير ربط مرفوضين', async () => {
    await assertFails(setDoc(reqRef(asAnon(), 'st1_g1'), newReq()));
    await assertFails(setDoc(reqRef(as('oldU'), 'st1_g1'), newReq({ requestedBy: 'oldU' })));
    await assertFails(setDoc(reqRef(as('otherU'), 'st1_g1'), newReq({ requestedBy: 'otherU' })));
    await assertFails(setDoc(reqRef(as('adminA'), 'st1_g1'), newReq({ requestedBy: 'adminA' })));
    await assertFails(setDoc(reqRef(as('teacherA'), 'st1_g1'), newReq({ requestedBy: 'teacherA' })));
  });

  it('الـ id لازم studentId_groupId', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'randomid'), newReq()));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g2'), newReq())); // موجود أصلًا ومعلّق
    await assertFails(setDoc(reqRef(as('studentU'), 'st2_g1'), newReq()));
  });

  it('requestedBy لازم يكون صاحب الطلب', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ requestedBy: 'guardianU' })));
  });

  it('الحالة لازم pending ومفيش حقول قرار', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ status: 'approved' })));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ decidedBy: 'adminA' })));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ extra: 1 })));
  });

  it('createdAt لازم وقت السيرفر', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ createdAt: Timestamp.fromDate(new Date('2020-01-01')) })));
  });

  it('حقل ناقص مرفوض', async () => {
    const data = newReq();
    delete data.groupName;
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), data));
  });

  it('الأسماء المنسوخة لازم تطابق الأصل', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ studentName: 'اسم تاني' })));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ groupName: 'اسم تاني' })));
  });

  it('centerId لازم السنتر بتاع المسار', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq({ centerId: B })));
  });

  it('مجموعة مؤرشفة أو مش موجودة أو من صف تاني أو من غير صف مرفوضة', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_gArch'),
      newReq({ groupId: 'gArch', groupName: 'قديمة' })));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_gNope'),
      newReq({ groupId: 'gNope', groupName: 'x' })));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_gOther'),
      newReq({ groupId: 'gOther', groupName: 'أولى ثانوي' })));
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_gNoGrade'),
      newReq({ groupId: 'gNoGrade', groupName: 'من غير صف' })));
  });

  it('طالب من غير صف محدد مرفوض (حتى لو المجموعة من غير صف)', async () => {
    await assertFails(setDoc(reqRef(as('noGradeU'), 'stNoGrade_g1'),
      newReq({ studentId: 'stNoGrade', studentName: 'من غير صف', requestedBy: 'noGradeU' })));
    await assertFails(setDoc(reqRef(as('noGradeU'), 'stNoGrade_gNoGrade'),
      newReq({ studentId: 'stNoGrade', studentName: 'من غير صف', groupId: 'gNoGrade',
               groupName: 'من غير صف', requestedBy: 'noGradeU' })));
  });

  it('طالب مسجّل في المجموعة أصلًا أو مؤرشف مرفوض', async () => {
    await assertFails(setDoc(reqRef(as('inU'), 'stIn_g1'),
      newReq({ studentId: 'stIn', studentName: 'مسجل', requestedBy: 'inU' })));
    await assertFails(setDoc(reqRef(as('archU'), 'stArch_g1'),
      newReq({ studentId: 'stArch', studentName: 'مؤرشف', requestedBy: 'archU' })));
  });
});

describe('groupRequests — القراءة', () => {
  it('الأدمن يقرا المعلّقة (get و list)', async () => {
    await assertSucceeds(getDoc(reqRef(as('adminA'), 'st1_g2')));
    await assertSucceeds(getDocs(query(reqsCol(as('adminA')), where('status', '==', 'pending'))));
  });

  it('الطالب وولي الأمر المربوط يقرا طلبات الطالب', async () => {
    await assertSucceeds(getDoc(reqRef(as('studentU'), 'st1_g2')));
    await assertSucceeds(getDocs(query(reqsCol(as('guardianU')), where('studentId', '==', 'st1'))));
    await assertSucceeds(getDocs(query(reqsCol(as('studentU')), where('studentId', '==', 'st1'))));
  });

  it('ربط متفك، طالب تاني، معلم، أدمن سنتر تاني، ومجهول مرفوضين', async () => {
    await assertFails(getDoc(reqRef(as('oldU'), 'st1_g2')));
    await assertFails(getDoc(reqRef(as('otherU'), 'st1_g2')));
    await assertFails(getDoc(reqRef(as('teacherA'), 'st1_g2')));
    await assertFails(getDoc(reqRef(as('adminB'), 'st1_g2')));
    await assertFails(getDoc(reqRef(asAnon(), 'st1_g2')));
    await assertFails(getDocs(query(reqsCol(as('otherU')), where('studentId', '==', 'st1'))));
  });

  it('الطالب مينفعش يعمل list من غير تقييد بالطالب', async () => {
    await assertFails(getDocs(reqsCol(as('studentU'))));
  });
});

describe('groupRequests — القبول والرفض (الأدمن)', () => {
  it('القبول مع التسجيل الفعلي في نفس الـ Batch', async () => {
    await assertSucceeds(approveBatch(as('adminA')).commit());
  });

  it('القبول من غير تسجيل الطالب أو المجموعة مرفوض', async () => {
    await assertFails(approveBatch(as('adminA'), { enrollStudent: false }).commit());
    await assertFails(approveBatch(as('adminA'), { enrollGroup: false }).commit());
    await assertFails(updateDoc(reqRef(as('adminA'), 'st1_g2'), {
      status: 'approved', decidedBy: 'adminA', decidedAt: serverTimestamp(),
    }));
  });

  it('decidedBy و decidedAt لازم الأدمن ووقت السيرفر', async () => {
    await assertFails(approveBatch(as('adminA'), { over: { decidedBy: 'someoneElse' } }).commit());
    await assertFails(approveBatch(as('adminA'), {
      over: { decidedAt: Timestamp.fromDate(new Date('2020-01-01')) } }).commit());
  });

  it('الرفض', async () => {
    await assertSucceeds(updateDoc(reqRef(as('adminA'), 'st1_g2'), {
      status: 'rejected', decidedBy: 'adminA', decidedAt: serverTimestamp(),
    }));
  });

  it('قرار على طلب مش معلّق، أو حالة غريبة، أو تعديل حقول تانية مرفوض', async () => {
    await putExisting('st1_g1', { status: 'rejected', decidedBy: 'adminA', decidedAt: Timestamp.now() });
    await assertFails(updateDoc(reqRef(as('adminA'), 'st1_g1'), {
      status: 'approved', decidedBy: 'adminA', decidedAt: serverTimestamp(),
    }));
    await assertFails(updateDoc(reqRef(as('adminA'), 'st1_g2'), {
      status: 'pending', decidedBy: 'adminA', decidedAt: serverTimestamp(),
    }));
    await assertFails(updateDoc(reqRef(as('adminA'), 'st1_g2'), {
      status: 'rejected', decidedBy: 'adminA', decidedAt: serverTimestamp(), groupName: 'x',
    }));
  });

  it('الطالب، ولي الأمر، المعلم، وأدمن سنتر تاني مينفعش يقرروا', async () => {
    const decision = { status: 'rejected', decidedBy: 'x', decidedAt: serverTimestamp() };
    await assertFails(updateDoc(reqRef(as('studentU'), 'st1_g2'), { ...decision, decidedBy: 'studentU' }));
    await assertFails(updateDoc(reqRef(as('studentU'), 'st1_g2'), {
      status: 'approved', decidedBy: 'studentU', decidedAt: serverTimestamp() }));
    await assertFails(updateDoc(reqRef(as('guardianU'), 'st1_g2'), { ...decision, decidedBy: 'guardianU' }));
    await assertFails(updateDoc(reqRef(as('teacherA'), 'st1_g2'), { ...decision, decidedBy: 'teacherA' }));
    await assertFails(updateDoc(reqRef(as('adminB'), 'st1_g2'), { ...decision, decidedBy: 'adminB' }));
  });
});

describe('groupRequests — الإلغاء', () => {
  it('الطالب وولي الأمر يلغوا الطلب المعلّق', async () => {
    await assertSucceeds(updateDoc(reqRef(as('studentU'), 'st1_g2'), { status: 'cancelled' }));
  });

  it('ولي الأمر كمان', async () => {
    await assertSucceeds(updateDoc(reqRef(as('guardianU'), 'st1_g2'), { status: 'cancelled' }));
  });

  it('مربوط بطالب تاني، ربط متفك، ومجهول مرفوضين', async () => {
    await assertFails(updateDoc(reqRef(as('otherU'), 'st1_g2'), { status: 'cancelled' }));
    await assertFails(updateDoc(reqRef(as('oldU'), 'st1_g2'), { status: 'cancelled' }));
    await assertFails(updateDoc(reqRef(asAnon(), 'st1_g2'), { status: 'cancelled' }));
  });

  it('الإلغاء بيغيّر الحالة بس، ومن معلّق بس', async () => {
    await assertFails(updateDoc(reqRef(as('studentU'), 'st1_g2'), { status: 'cancelled', groupName: 'x' }));
    await assertFails(updateDoc(reqRef(as('studentU'), 'st1_g2'), { status: 'approved' }));
    await putExisting('st1_g1', { status: 'rejected', decidedBy: 'adminA', decidedAt: Timestamp.now() });
    await assertFails(updateDoc(reqRef(as('studentU'), 'st1_g1'), { status: 'cancelled' }));
  });
});

describe('groupRequests — طلب جديد بعد قرار قديم', () => {
  it('بعد الرفض الطالب يبعت طلب جديد بيكتب فوق القديم', async () => {
    await putExisting('st1_g1', { status: 'rejected', decidedBy: 'adminA', decidedAt: Timestamp.now() });
    await assertSucceeds(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq()));
  });

  it('بعد الإلغاء', async () => {
    await putExisting('st1_g1', { status: 'cancelled' });
    await assertSucceeds(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq()));
  });

  it('بعد قبول قديم والأدمن شال الطالب من المجموعة', async () => {
    await putExisting('st1_g1', { status: 'approved', decidedBy: 'adminA', decidedAt: Timestamp.now() });
    await assertSucceeds(setDoc(reqRef(as('studentU'), 'st1_g1'), newReq()));
  });

  it('طلب معلّق مينفعش يتكتب فوقه', async () => {
    await assertFails(setDoc(reqRef(as('studentU'), 'st1_g2'),
      newReq({ groupId: 'g2', groupName: 'كيمياء' })));
  });

  it('تعديل جزئي بيسيب حقول القرار القديمة مرفوض (لازم مستند جديد نضيف)', async () => {
    await putExisting('st1_g1', { status: 'rejected', decidedBy: 'adminA', decidedAt: Timestamp.now() });
    await assertFails(updateDoc(reqRef(as('studentU'), 'st1_g1'), {
      status: 'pending', createdAt: serverTimestamp(),
    }));
  });

  it('غير المربوط مينفعش يكتب فوق طلب قديم', async () => {
    await putExisting('st1_g1', { status: 'rejected', decidedBy: 'adminA', decidedAt: Timestamp.now() });
    await assertFails(setDoc(reqRef(as('otherU'), 'st1_g1'), newReq({ requestedBy: 'otherU' })));
  });
});

describe('groupRequests — الحذف', () => {
  it('ممنوع لأي حد حتى الأدمن', async () => {
    await assertFails(deleteDoc(reqRef(as('adminA'), 'st1_g2')));
    await assertFails(deleteDoc(reqRef(as('studentU'), 'st1_g2')));
  });
});
