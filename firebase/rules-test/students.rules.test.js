// اختبارات Rules قسم الطلاب (خطوة 3.1).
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
  doc, collection, getDoc, getDocs, setDoc, updateDoc, deleteDoc,
  writeBatch, serverTimestamp,
} = require('firebase/firestore');

const A = 'centerA';
const B = 'centerB';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (p, data) => setDoc(doc(db, p), data);
    await put(`centers/${A}`, { name: 'مركز النور', year: 2026, createdBy: 'adminA', lateAfterMinutes: 15 });
    await put(`centers/${A}/members/adminA`, { role: 'admin', name: 'Admin A', active: true, createdBy: 'adminA' });
    await put(`centers/${A}/members/teacherA`, { role: 'teacher', name: 'Teacher A', active: true, createdBy: 'teacherA' });
    await put(`centers/${A}/members/assistantA`, { role: 'assistant', name: 'Assistant A', active: true, createdBy: 'assistantA' });
    await put(`centers/${B}`, { name: 'مركز تاني', year: 2026, createdBy: 'adminB', lateAfterMinutes: 15 });
    await put(`centers/${B}/members/adminB`, { role: 'admin', name: 'Admin B', active: true, createdBy: 'adminB' });
  });
}

const studentData = (no, over = {}) => ({
  centerId: A, studentNo: no, fullName: 'أحمد علي', searchKey: 'احمد علي',
  phone: '01012345678', grade: 'الصف الأول', groupIds: [], status: 'active',
  createdAt: serverTimestamp(), createdBy: 'adminA', ...over,
});

/** تجهيز طالب موجود من غير قواعد: الإنشاء اليدوي بقى ممنوع. */
async function seedStudent(id, no, student = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `centers/${A}/students/${id}`), studentData(no, student));
    await setDoc(doc(db, `centers/${A}/counters/students`), { next: no + 1 });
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

describe('students — الإنشاء', () => {
  it('الأدمن ما يقدرش يضيف طالب مباشرة (الإنشاء بالكود بس)', async () => {
    const db = as('adminA');
    const b = writeBatch(db);
    b.set(doc(db, `centers/${A}/students/s1`), studentData(1));
    b.set(doc(db, `centers/${A}/counters/students`), { next: 2 });
    await assertFails(b.commit());
  });

  it('أي مستخدم تاني ما يقدرش ينشئ طالب', async () => {
    await assertFails(setDoc(doc(as('stranger'), `centers/${A}/students/s1`), studentData(1)));
    await assertFails(setDoc(doc(as('teacherA'), `centers/${A}/students/s1`), studentData(1)));
  });

  it('العدّاد ما يتكتبش بقيمة غلط ولا من غير الأدمن', async () => {
    // الأدمن مسموح له يبدأ العدّاد بـ 2 بس (نفس اللي بيحصل وقت أول كود).
    await assertFails(setDoc(doc(as('adminA'), `centers/${A}/counters/students`), { next: 5 }));
    await assertFails(setDoc(doc(as('teacherA'), `centers/${A}/counters/students`), { next: 2 }));
  });
});

describe('students — القراءة', () => {
  beforeEach(async () => {
    await seedStudent('s1', 1);
  });

  it('الأدمن يقرا ويعمل list', async () => {
    const db = as('adminA');
    await assertSucceeds(getDoc(doc(db, `centers/${A}/students/s1`)));
    await assertSucceeds(getDocs(collection(db, `centers/${A}/students`)));
  });

  it('أدمن سنتر تاني ما يقراش', async () => {
    const db = as('adminB');
    await assertFails(getDoc(doc(db, `centers/${A}/students/s1`)));
    await assertFails(getDocs(collection(db, `centers/${A}/students`)));
  });

  it('المعلم والمساعد النشطين يقروا، والمعطّل وسنتر تاني لا', async () => {
    await assertSucceeds(getDoc(doc(as('teacherA'), `centers/${A}/students/s1`)));
    await assertSucceeds(getDoc(doc(as('assistantA'), `centers/${A}/students/s1`)));
    await assertFails(getDoc(doc(as('adminB'), `centers/${A}/students/s1`)));
  });
});

describe('students — التعديل والأرشفة', () => {
  beforeEach(async () => {
    await seedStudent('s1', 1);
  });

  const ref = (db) => doc(db, `centers/${A}/students/s1`);

  it('الأدمن يعدّل البيانات', async () => {
    await assertSucceeds(updateDoc(ref(as('adminA')), {
      fullName: 'أحمد محمد', searchKey: 'احمد محمد', phone: '01112345678', grade: 'الصف الثاني',
    }));
  });

  it('الأدمن يأرشف ويسترجع', async () => {
    const db = as('adminA');
    await assertSucceeds(updateDoc(ref(db), { status: 'archived' }));
    await assertSucceeds(updateDoc(ref(db), { status: 'active' }));
  });

  it('حالة غير معروفة مرفوضة', async () => {
    await assertFails(updateDoc(ref(as('adminA')), { status: 'deleted' }));
  });

  it('الرقم التسلسلي ما يتغيّرش', async () => {
    await assertFails(updateDoc(ref(as('adminA')), { studentNo: 99 }));
  });

  it('centerId و createdBy ما يتغيّروش', async () => {
    const db = as('adminA');
    await assertFails(updateDoc(ref(db), { centerId: B }));
    await assertFails(updateDoc(ref(db), { createdBy: 'x' }));
  });

  it('المعلم والمساعد ما يعدّلوش', async () => {
    await assertFails(updateDoc(ref(as('teacherA')), { grade: 'x' }));
    await assertFails(updateDoc(ref(as('assistantA')), { status: 'archived' }));
  });

  it('أدمن سنتر تاني ما يعدّلش', async () => {
    await assertFails(updateDoc(ref(as('adminB')), { grade: 'x' }));
  });

  it('delete ممنوع حتى على الأدمن', async () => {
    await assertFails(deleteDoc(ref(as('adminA'))));
  });
});

describe('counters', () => {
  it('delete ممنوع', async () => {
    await seedStudent('s1', 1);
    await assertFails(deleteDoc(doc(as('adminA'), `centers/${A}/counters/students`)));
  });
});
