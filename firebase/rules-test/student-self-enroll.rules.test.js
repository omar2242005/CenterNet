// تسجيل الطالب نفسه في مجموعات صفه (من غير موافقة ولا حد أقصى للعدد).
//  - الطالب (ربط student) يغيّر student.groupIds + group.studentIds في Batch واحد.
//  - الدخول: مجموعة نشطة من نفس الصف وفيها مكان (السعة من حجم studentIds).
//  - الخروج: دايمًا مسموح. ولي الأمر ما يسجّلش.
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
  doc, collection, getDocs, getDoc, query, where, setDoc, updateDoc, writeBatch, arrayUnion, arrayRemove, Timestamp,
} = require('firebase/firestore');

const A = 'centerA';
const G1 = 'الصف الأول الثانوي';
const G2 = 'الصف الثاني الثانوي';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const stRef = (db, id) => doc(db, `centers/${A}/students/${id}`);
const grRef = (db, id) => doc(db, `centers/${A}/groups/${id}`);

const group = (over = {}) => ({
  centerId: A, name: 'جبر', subject: 'رياضة', grade: G1, teacherId: 'teacherA',
  teacherName: 'أ. محمد', assistantIds: [], room: '1', monthlyFee: 10000, slots: [],
  studentIds: [], status: 'active', createdAt: Timestamp.now(), createdBy: 'adminA', ...over,
});

const student = (no, groupIds, over = {}) => ({
  centerId: A, studentNo: no, fullName: 'أحمد', searchKey: 'احمد', phone: '01011112222',
  grade: G1, groupIds, status: 'active', createdAt: Timestamp.now(), createdBy: 'adminA', ...over,
});

async function link(db, uid, sid, kind) {
  await setDoc(doc(db, `centers/${A}/studentLinks/${uid}_${sid}`), {
    centerId: A, uid, studentId: sid, kind, status: 'active', inviteCode: 'CODE0001',
    ...(kind === 'guardian' ? { relation: 'أب' } : {}), createdAt: Timestamp.now(), createdBy: uid,
  });
  await setDoc(doc(db, `centers/${A}/linkedUsers/${uid}`), { count: 1, sid });
}

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (p, data) => setDoc(doc(db, p), data);
    await put(`centers/${A}`, { name: 'مركز', year: 2026, createdBy: 'adminA', lateAfterMinutes: 15 });
    await put(`centers/${A}/members/adminA`, { role: 'admin', name: 'Admin', active: true, createdBy: 'adminA' });
    await put(`centers/${A}/members/teacherA`, { role: 'teacher', name: 'T', active: true, createdBy: 'teacherA' });

    await put(`centers/${A}/groups/g1`, group());
    await put(`centers/${A}/groups/gOther`, group({ grade: G2 }));
    await put(`centers/${A}/groups/gOld`, group({ status: 'archived' }));
    await put(`centers/${A}/groups/gFull`, group({ capacity: 1, studentIds: ['sx'] }));
    await put(`centers/${A}/groups/gRoom`, group({ capacity: 2, studentIds: ['sx'] }));
    await put(`centers/${A}/groups/gLegacy`, (({ studentIds, ...rest }) => rest)(group()));

    await put(`centers/${A}/students/s1`, student(1, ['g2']));
    await put(`centers/${A}/groups/g2`, group({ name: 'عربي', studentIds: ['s1'] }));
    await put(`centers/${A}/students/s2`, student(2, []));
    await put(`centers/${A}/students/sNoGrade`, student(3, [], { grade: '' }));
    await link(db, 'stu1', 's1', 'student');
    await link(db, 'gu1', 's1', 'guardian');
    await link(db, 'stu2', 's2', 'student');
    await link(db, 'stuNoGrade', 'sNoGrade', 'student');
  });
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-centernet',
    firestore: { rules: fs.readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8') },
  });
});
after(async () => { await env.cleanup(); });
beforeEach(async () => { await env.clearFirestore(); await seed(); });

/** الطالب بيدخل مجموعة: studentIds + groupIds في Batch واحد. */
function join(db, sid, gid, { skipStudent = false, skipGroup = false } = {}) {
  const b = writeBatch(db);
  if (!skipStudent) b.update(stRef(db, sid), { groupIds: arrayUnion(gid) });
  if (!skipGroup) b.update(grRef(db, gid), { studentIds: arrayUnion(sid) });
  return b.commit();
}

function leave(db, sid, gid, { skipStudent = false, skipGroup = false } = {}) {
  const b = writeBatch(db);
  if (!skipStudent) b.update(stRef(db, sid), { groupIds: arrayRemove(gid) });
  if (!skipGroup) b.update(grRef(db, gid), { studentIds: arrayRemove(sid) });
  return b.commit();
}

describe('الطالب يسجّل نفسه', () => {
  it('يدخل مجموعة نشطة من صفه', async () => {
    await assertSucceeds(join(as('stu1'), 's1', 'g1'));
  });

  it('يدخل أكتر من 6 مجموعات (مفيش حد أقصى)', async () => {
    const db = as('stu2');
    for (let i = 0; i < 7; i += 1) {
      const gid = `extra${i}`;
      await env.withSecurityRulesDisabled(async (ctx) => {
        await setDoc(grRef(ctx.firestore(), gid), group({ name: `م${i}` }));
      });
      await assertSucceeds(join(db, 's2', gid));
    }
  });

  it('يدخل مجموعة قديمة من غير studentIds', async () => {
    await assertSucceeds(join(as('stu2'), 's2', 'gLegacy'));
  });

  it('يدخل مجموعة فيها مكان (السعة)', async () => {
    await assertSucceeds(join(as('stu2'), 's2', 'gRoom'));
  });

  it('مجموعة السعة مليانة مرفوضة', async () => {
    await assertFails(join(as('stu2'), 's2', 'gFull'));
  });

  it('مجموعة من صف تاني مرفوضة', async () => {
    await assertFails(join(as('stu2'), 's2', 'gOther'));
  });

  it('مجموعة مؤرشفة مرفوضة', async () => {
    await assertFails(join(as('stu2'), 's2', 'gOld'));
  });

  it('طالب من غير صف مرفوض', async () => {
    await assertFails(join(as('stuNoGrade'), 'sNoGrade', 'g1'));
  });

  it('لازم يتعدّل الاتنين في نفس الـ Batch', async () => {
    await assertFails(join(as('stu2'), 's2', 'g1', { skipGroup: true }));
    await assertFails(join(as('stu2'), 's2', 'g1', { skipStudent: true }));
  });

  it('مينفعش يسجّل طالب تاني', async () => {
    const db = as('stu2');
    const b = writeBatch(db);
    b.update(stRef(db, 's1'), { groupIds: arrayUnion('g1') });
    b.update(grRef(db, 'g1'), { studentIds: arrayUnion('s1') });
    await assertFails(b.commit());
  });

  it('ولي الأمر ما يسجّلش', async () => {
    await assertFails(join(as('gu1'), 's1', 'g1'));
  });

  it('مجموعتين في عملية واحدة مرفوض', async () => {
    const db = as('stu2');
    const b = writeBatch(db);
    b.update(stRef(db, 's2'), { groupIds: arrayUnion('g1', 'gRoom') });
    b.update(grRef(db, 'g1'), { studentIds: arrayUnion('s2') });
    await assertFails(b.commit());
  });

  it('مينفعش يعدّل غير groupIds', async () => {
    const db = as('stu2');
    const b = writeBatch(db);
    b.update(stRef(db, 's2'), { groupIds: arrayUnion('g1'), grade: G2 });
    b.update(grRef(db, 'g1'), { studentIds: arrayUnion('s2') });
    await assertFails(b.commit());
    await assertFails(updateDoc(grRef(db, 'g1'), { capacity: 100 }));
  });

  it('غريب مش مربوط مرفوض', async () => {
    await assertFails(join(as('stranger'), 's2', 'g1'));
  });
});

describe('الطالب يشيل نفسه', () => {
  it('يخرج من مجموعته', async () => {
    await assertSucceeds(leave(as('stu1'), 's1', 'g2'));
  });

  it('يخرج حتى لو المجموعة اتأرشفت', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(grRef(ctx.firestore(), 'g2'), { status: 'archived' });
    });
    await assertSucceeds(leave(as('stu1'), 's1', 'g2'));
  });

  it('مجموعة مش مسجل فيها مرفوض', async () => {
    await assertFails(leave(as('stu2'), 's2', 'g1'));
  });

  it('لازم يتعدّل الاتنين في نفس الـ Batch', async () => {
    await assertFails(leave(as('stu1'), 's1', 'g2', { skipStudent: true }));
  });

  it('ولي الأمر ما يشيلش', async () => {
    await assertFails(leave(as('gu1'), 's1', 'g2'));
  });
});

describe('الأدمن', () => {
  it('لسه يسجّل ويلغي من غير قيود الصف والسعة', async () => {
    const db = as('adminA');
    const b = writeBatch(db);
    b.update(stRef(db, 's2'), { groupIds: arrayUnion('gFull') });
    b.update(grRef(db, 'gFull'), { studentIds: arrayUnion('s2') });
    await assertSucceeds(b.commit());
  });

  it('teacherName نص بحد أقصى 120', async () => {
    const db = as('adminA');
    await assertSucceeds(updateDoc(grRef(db, 'g1'), { teacherName: 'أ. علي' }));
    await assertFails(updateDoc(grRef(db, 'g1'), { teacherName: 'ا'.repeat(121) }));
    await assertFails(updateDoc(grRef(db, 'g1'), { teacherName: 5 }));
  });
});

describe('قراءة قائمة المجموعات (تضييق list)', () => {
  const col = (db) => collection(db, `centers/${A}/groups`);
  const classQ = (db, grade) => query(col(db), where('status', '==', 'active'), where('grade', '==', grade));

  it('الطالب يعمل list لمجموعات صفه النشطة', async () => {
    await assertSucceeds(getDocs(classQ(as('stu1'), G1)));
  });
  it('الطالب مايقراش مجموعات صف تاني', async () => {
    await assertFails(getDocs(classQ(as('stu1'), G2)));
  });
  it('الطالب مايعملش list من غير فلتر الصف والحالة', async () => {
    await assertFails(getDocs(col(as('stu1'))));
    await assertFails(getDocs(query(col(as('stu1')), where('grade', '==', G1))));
  });
  it('ولي الأمر مايعملش list غير لصف طفله (تفاصيل في guardian-class-groups)', async () => {
    await assertSucceeds(getDocs(classQ(as('gu1'), G1)));
    await assertFails(getDocs(classQ(as('gu1'), G2)));
    await assertFails(getDocs(col(as('gu1'))));
  });
  it('الـ get بالـ id لسه مسموح للمربوط', async () => {
    await assertSucceeds(getDoc(grRef(as('stu1'), 'g2')));
    await assertSucceeds(getDoc(grRef(as('gu1'), 'g2')));
  });
  it('الأدمن لسه يقرا القايمة كلها', async () => {
    await assertSucceeds(getDocs(col(as('adminA'))));
  });
});
