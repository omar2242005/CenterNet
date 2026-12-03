// [v12] تضييق قراءة الطلاب للموظفين (بند 6).
//  - المعلم/المساعد مبقاش يعمل list على الطلاب، وبيعمل get للطالب بس لو هو
//    معلم/مساعد في مجموعة من student.groupIds.
//  - group.studentIds: الأدمن بس بيكتبها، مع student.groupIds في نفس الـ Batch.
//  - مفيش حد أقصى لمجموعات الطالب؛ الموظف بيتفحص أول 6 مجموعات بس (محدودية معروفة).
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
  doc, collection, getDoc, getDocs, setDoc, updateDoc, writeBatch,
  query, where, arrayUnion, arrayRemove, Timestamp, serverTimestamp,
} = require('firebase/firestore');

const A = 'centerA';
const B = 'centerB';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();

const slot = { weekday: 4, startMinutes: 1020, durationMinutes: 90 };

const groupData = (over = {}) => ({
  centerId: A, name: 'مجموعة', subject: 'رياضيات',
  grade: 'الصف الثالث الإعدادي', teacherId: 'teacherA', assistantIds: [],
  room: 'قاعة 1', monthlyFee: 45000, slots: [slot], studentIds: [],
  status: 'active', createdAt: Timestamp.now(), createdBy: 'adminA', ...over,
});

const studentData = (no, groupIds, over = {}) => ({
  centerId: A, studentNo: no, fullName: 'أحمد علي', searchKey: 'احمد علي',
  phone: '01012345678', grade: 'الصف الأول الثانوي', groupIds, status: 'active',
  createdAt: Timestamp.now(), createdBy: 'adminA', ...over,
});

const studentRef = (db, id) => doc(db, `centers/${A}/students/${id}`);
const groupRef = (db, id) => doc(db, `centers/${A}/groups/${id}`);

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (p, data) => setDoc(doc(db, p), data);

    await put(`centers/${A}`, { name: 'مركز النور', year: 2026, createdBy: 'adminA', lateAfterMinutes: 15 });
    await put(`centers/${A}/members/adminA`, { role: 'admin', name: 'Admin A', active: true, createdBy: 'adminA' });
    await put(`centers/${A}/members/teacherA`, { role: 'teacher', name: 'Teacher A', active: true, createdBy: 'teacherA' });
    await put(`centers/${A}/members/teacherB`, { role: 'teacher', name: 'Teacher B', active: true, createdBy: 'teacherB' });
    await put(`centers/${A}/members/assistantA`, { role: 'assistant', name: 'Assistant A', active: true, createdBy: 'assistantA' });
    await put(`centers/${A}/members/offTeacher`, { role: 'teacher', name: 'Off', active: false, createdBy: 'offTeacher' });
    await put(`centers/${B}`, { name: 'مركز تاني', year: 2026, createdBy: 'adminB', lateAfterMinutes: 15 });
    await put(`centers/${B}/members/adminB`, { role: 'admin', name: 'Admin B', active: true, createdBy: 'adminB' });

    // g1: معلم A + مساعد A. g2: معلم B. g4: معلم معطّل.
    await put(`centers/${A}/groups/g1`, groupData({ assistantIds: ['assistantA'], studentIds: ['s1', 's2'] }));
    await put(`centers/${A}/groups/g2`, groupData({ teacherId: 'teacherB', studentIds: ['s2', 's3'] }));
    await put(`centers/${A}/groups/g4`, groupData({ teacherId: 'offTeacher', studentIds: ['s5'] }));

    await put(`centers/${A}/students/s1`, studentData(1, ['g1']));
    await put(`centers/${A}/students/s2`, studentData(2, ['g1', 'g2']));
    await put(`centers/${A}/students/s3`, studentData(3, ['g2']));
    await put(`centers/${A}/students/s4`, studentData(4, []));
    await put(`centers/${A}/students/s5`, studentData(5, ['g4']));
  });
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

describe('[v12] students — get للموظف', () => {
  it('المعلم يقرا طلاب مجموعاته بس', async () => {
    const db = as('teacherA');
    await assertSucceeds(getDoc(studentRef(db, 's1')));
    await assertSucceeds(getDoc(studentRef(db, 's2'))); // في g1 و g2
    await assertFails(getDoc(studentRef(db, 's3'))); // g2 بس (معلم B)
    await assertFails(getDoc(studentRef(db, 's4'))); // من غير مجموعات
  });

  it('معلم تاني يقرا طلابه هو بس', async () => {
    const db = as('teacherB');
    await assertSucceeds(getDoc(studentRef(db, 's2')));
    await assertSucceeds(getDoc(studentRef(db, 's3')));
    await assertFails(getDoc(studentRef(db, 's1')));
  });

  it('المساعد يقرا طلاب مجموعته بس', async () => {
    const db = as('assistantA');
    await assertSucceeds(getDoc(studentRef(db, 's1')));
    await assertSucceeds(getDoc(studentRef(db, 's2')));
    await assertFails(getDoc(studentRef(db, 's3')));
  });

  it('المعلم المعطّل مبيقراش حتى طلاب مجموعته', async () => {
    await assertFails(getDoc(studentRef(as('offTeacher'), 's5')));
  });

  it('أدمن سنتر تاني ومستخدم غريب ما يقروش', async () => {
    await assertFails(getDoc(studentRef(as('adminB'), 's1')));
    await assertFails(getDoc(studentRef(as('stranger'), 's1')));
  });

  it('الأدمن يقرا أي طالب', async () => {
    const db = as('adminA');
    for (const id of ['s1', 's2', 's3', 's4', 's5']) {
      await assertSucceeds(getDoc(studentRef(db, id)));
    }
  });

  it('الموظف النشط يقرا طالب مش موجود (مش خطأ صلاحيات)، والغريب لأ', async () => {
    const snap = await assertSucceeds(getDoc(studentRef(as('teacherA'), 'nope')));
    if (snap.exists()) throw new Error('المفروض الطالب مش موجود');
    await assertFails(getDoc(studentRef(as('stranger'), 'nope')));
  });

  it('الطالب المربوط لسه يقرا نفسه (get)', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), `centers/${A}/studentLinks/stu1_s4`), {
        centerId: A, uid: 'stu1', studentId: 's4', kind: 'student', status: 'active',
        createdAt: Timestamp.now(), createdBy: 'stu1',
      });
    });
    await assertSucceeds(getDoc(studentRef(as('stu1'), 's4')));
    await assertFails(getDoc(studentRef(as('stu1'), 's1')));
  });
});

describe('[v12] students — list للأدمن بس', () => {
  const col = (db) => collection(db, `centers/${A}/students`);

  it('الأدمن يعمل list', async () => {
    await assertSucceeds(getDocs(col(as('adminA'))));
  });

  it('المعلم والمساعد ما يعملوش list، حتى باستعلام مقيّد بمجموعتهم', async () => {
    for (const uid of ['teacherA', 'assistantA']) {
      const db = as(uid);
      await assertFails(getDocs(col(db)));
      await assertFails(getDocs(query(col(db), where('groupIds', 'array-contains', 'g1'))));
    }
  });
});

describe('[v12] قراءة الموظف للطالب اللي في 6 مجموعات', () => {
  async function seedSixGroups(staffGroupIndex) {
    // 6 مجموعات؛ المعلم A بيدرّس واحدة منهم بس (في الترتيب اللي بنحدده).
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      const ids = [];
      for (let i = 0; i < 6; i += 1) {
        const id = `six${i}`;
        ids.push(id);
        await setDoc(doc(db, `centers/${A}/groups/${id}`), groupData({
          teacherId: i === staffGroupIndex ? 'teacherA' : 'teacherB',
          studentIds: ['s6'],
        }));
      }
      await setDoc(doc(db, `centers/${A}/students/s6`), studentData(6, ids));
    });
  }

  it('المعلم في آخر (السادسة) مجموعة للطالب يقرا الطالب', async () => {
    await seedSixGroups(5);
    await assertSucceeds(getDoc(studentRef(as('teacherA'), 's6')));
  });

  it('المعلم في أول مجموعة للطالب يقرا الطالب', async () => {
    await seedSixGroups(0);
    await assertSucceeds(getDoc(studentRef(as('teacherA'), 's6')));
  });

  it('معلم مش في أي مجموعة من الست مبيقراش (ومفيش تجاوز لحد القراءات)', async () => {
    await seedSixGroups(5);
    await assertFails(getDoc(studentRef(as('assistantA'), 's6')));
  });

  it('الأدمن يسجّل الطالب في أكتر من 6 مجموعات (مفيش حد أقصى)', async () => {
    const db = as('adminA');
    const seven = ['g1', 'g2', 'g3', 'g4', 'g5', 'g6', 'g7'];
    await assertSucceeds(updateDoc(studentRef(db, 's4'), { groupIds: seven }));
  });

  it('معلم المجموعة السابعة مبيقراش الطالب (محدودية معروفة)', async () => {
    await seedSixGroups(5);
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, `centers/${A}/groups/seven`), groupData({ teacherId: 'teacherC', studentIds: ['s6'] }));
      await setDoc(doc(db, `centers/${A}/members/teacherC`), { role: 'teacher', name: 'C', active: true, createdBy: 'teacherC' });
      await updateDoc(doc(db, `centers/${A}/students/s6`), { groupIds: arrayUnion('seven') });
    });
    await assertFails(getDoc(studentRef(as('teacherC'), 's6')));
  });
});

describe('[v12] groups.studentIds — الكتابة', () => {
  it('الأدمن يسجّل طالب: groupIds و studentIds في Batch واحد', async () => {
    const db = as('adminA');
    const b = writeBatch(db);
    b.update(studentRef(db, 's4'), { groupIds: arrayUnion('g1') });
    b.update(groupRef(db, 'g1'), { studentIds: arrayUnion('s4') });
    await assertSucceeds(b.commit());
  });

  it('الأدمن يلغي تسجيل طالب: groupIds و studentIds في Batch واحد', async () => {
    const db = as('adminA');
    const b = writeBatch(db);
    b.update(studentRef(db, 's1'), { groupIds: arrayRemove('g1') });
    b.update(groupRef(db, 'g1'), { studentIds: arrayRemove('s1') });
    await assertSucceeds(b.commit());
  });

  it('المعلم والمساعد ما يكتبوش studentIds (حتى في مجموعتهم)', async () => {
    await assertFails(updateDoc(groupRef(as('teacherA'), 'g1'), { studentIds: arrayUnion('s4') }));
    await assertFails(updateDoc(groupRef(as('assistantA'), 'g1'), { studentIds: arrayUnion('s4') }));
  });

  it('أدمن سنتر تاني ما يكتبش studentIds', async () => {
    await assertFails(updateDoc(groupRef(as('adminB'), 'g1'), { studentIds: arrayUnion('s4') }));
  });

  it('studentIds مكررة أو مش قايمة مرفوضة', async () => {
    const db = as('adminA');
    await assertFails(updateDoc(groupRef(db, 'g1'), { studentIds: ['s1', 's1'] }));
    await assertFails(updateDoc(groupRef(db, 'g1'), { studentIds: 's1' }));
  });

  it('مجموعة قديمة من غير studentIds تتحدّث وتتعدّل عادي', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const old = groupData();
      delete old.studentIds;
      await setDoc(doc(ctx.firestore(), `centers/${A}/groups/gOld`), old);
    });
    const db = as('adminA');
    await assertSucceeds(updateDoc(groupRef(db, 'gOld'), { name: 'اسم جديد' }));
    await assertSucceeds(updateDoc(groupRef(db, 'gOld'), { studentIds: ['s1'] }));
  });
});

describe('[v12] groups.studentIds — الإنشاء', () => {
  const newGroup = (over = {}) => groupData({
    createdAt: serverTimestamp(), createdBy: 'adminA', ...over,
  });

  it('الأدمن ينشئ مجموعة بـ studentIds فاضية أو من غيرها', async () => {
    const db = as('adminA');
    await assertSucceeds(setDoc(groupRef(db, 'n1'), newGroup()));
    const noField = newGroup();
    delete noField.studentIds;
    await assertSucceeds(setDoc(groupRef(db, 'n2'), noField));
  });

  it('المعلم ينشئ مجموعته بـ studentIds فاضية', async () => {
    await assertSucceeds(setDoc(groupRef(as('teacherA'), 'n3'), newGroup({ createdBy: 'teacherA' })));
  });

  it('إنشاء مجموعة بطلاب جاهزين مرفوض', async () => {
    await assertFails(setDoc(groupRef(as('adminA'), 'n4'), newGroup({ studentIds: ['s1'] })));
    await assertFails(setDoc(groupRef(as('teacherA'), 'n5'), newGroup({ createdBy: 'teacherA', studentIds: ['s1'] })));
  });
});
