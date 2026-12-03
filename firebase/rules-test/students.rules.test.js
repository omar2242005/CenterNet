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
  writeBatch, serverTimestamp, Timestamp,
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
  phone: '01012345678', grade: 'الصف الأول الثانوي', groupIds: [], status: 'active',
  createdAt: serverTimestamp(), createdBy: 'adminA', ...over,
});

/** ربط حساب بسجل طالب (من غير قواعد: الاستهلاك والربط ليهم اختباراتهم). */
async function seedLink(uid, sid, kind = 'student', status = 'active') {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `centers/${A}/studentLinks/${uid}_${sid}`), {
      centerId: A, uid, studentId: sid, kind, status,
      createdAt: Timestamp.now(), createdBy: uid,
    });
  });
}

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

  // [v12] قراءة الموظف اتضيّقت لطلاب مجموعاته بس: التفاصيل في
  // students-staff-read-v12.rules.test.js. s1 هنا من غير مجموعات.
  it('[v12] المعلم والمساعد ما يقروش طالب مش في مجموعتهم، ولا يعملوا list', async () => {
    await assertFails(getDoc(doc(as('teacherA'), `centers/${A}/students/s1`)));
    await assertFails(getDoc(doc(as('assistantA'), `centers/${A}/students/s1`)));
    await assertFails(getDocs(collection(as('teacherA'), `centers/${A}/students`)));
    await assertFails(getDocs(collection(as('assistantA'), `centers/${A}/students`)));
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
      fullName: 'أحمد محمد', searchKey: 'احمد محمد', phone: '01112345678', grade: 'الصف الثاني الثانوي',
    }));
  });

  // [v11] قايمة الصفوف الموحدة.
  it('[v11] الأدمن يختار أي صف من القايمة أو يفضّيه', async () => {
    const db = as('adminA');
    for (const g of [
      'الصف الأول الابتدائي', 'الصف السادس الابتدائي', 'الصف الأول الإعدادي',
      'الصف الثالث الإعدادي', 'الصف الثالث الثانوي', '',
    ]) {
      await assertSucceeds(updateDoc(ref(db), { grade: g }));
    }
  });

  it('[v11] صف نص حر أو غير موجود أو بمسافات أو مش نص مرفوض', async () => {
    const db = as('adminA');
    await assertFails(updateDoc(ref(db), { grade: 'تالتة ثانوي' }));
    await assertFails(updateDoc(ref(db), { grade: 'الصف السابع الابتدائي' }));
    await assertFails(updateDoc(ref(db), { grade: 'الصف الأول الثانوي ' }));
    await assertFails(updateDoc(ref(db), { grade: 1 }));
  });

  it('[v11] الأرشفة بتفشل لو الصف المخزن نص حر قديم (لازم الهجرة الأول)', async () => {
    await seedStudent('s9', 9, { grade: 'تالتة ثانوي' });
    await assertFails(updateDoc(doc(as('adminA'), `centers/${A}/students/s9`), { status: 'archived' }));
    await assertSucceeds(updateDoc(doc(as('adminA'), `centers/${A}/students/s9`), { grade: 'الصف الثالث الثانوي' }));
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
    await assertFails(updateDoc(ref(as('teacherA')), { grade: 'الصف الثاني الثانوي' }));
    await assertFails(updateDoc(ref(as('assistantA')), { status: 'archived' }));
  });

  it('أدمن سنتر تاني ما يعدّلش', async () => {
    await assertFails(updateDoc(ref(as('adminB')), { grade: 'الصف الثاني الثانوي' }));
  });

  it('delete ممنوع حتى على الأدمن', async () => {
    await assertFails(deleteDoc(ref(as('adminA'))));
  });

  // [v10] الطالب يعدّل اسمه هو بس، عشان يفضل متزامن مع اسم حسابه.
  it('الطالب يعدّل اسمه هو في سجله', async () => {
    await seedLink('studentA', 's1');
    await assertSucceeds(updateDoc(ref(as('studentA')), {
      fullName: 'أحمد محمد', searchKey: 'احمد محمد',
    }));
  });

  it('الطالب ما يعدّلش الرقم ولا الصف ولا المجموعات ولا رقمه الدراسي', async () => {
    await seedLink('studentA', 's1');
    const db = as('studentA');
    await assertFails(updateDoc(ref(db), { phone: '01112345678' }));
    await assertFails(updateDoc(ref(db), { grade: 'الصف الثاني الثانوي' }));
    await assertFails(updateDoc(ref(db), { groupIds: ['g1'] }));
    await assertFails(updateDoc(ref(db), { studentNo: 99 }));
    await assertFails(updateDoc(ref(db), { status: 'archived' }));
  });

  it('الطالب ما يعدّلش اسم طالب تاني', async () => {
    await seedStudent('s2', 2);
    await seedLink('studentA', 's1');
    await assertFails(updateDoc(doc(as('studentA'), `centers/${A}/students/s2`), {
      fullName: 'اسم تاني', searchKey: 'اسم تاني',
    }));
  });

  it('ولي الأمر ما يعدّلش اسم الطالب', async () => {
    await seedLink('guardianA', 's1', 'guardian');
    await assertFails(updateDoc(ref(as('guardianA')), {
      fullName: 'اسم تاني', searchKey: 'اسم تاني',
    }));
  });

  it('الطالب اللي ربطه اتفك ما يعدّلش', async () => {
    await seedLink('studentA', 's1', 'student', 'unlinked');
    await assertFails(updateDoc(ref(as('studentA')), {
      fullName: 'اسم تاني', searchKey: 'اسم تاني',
    }));
  });

  it('الطالب اللي مش مربوط بالسجل ما يعدّلش', async () => {
    await assertFails(updateDoc(ref(as('studentB')), {
      fullName: 'اسم تاني', searchKey: 'اسم تاني',
    }));
  });
});

describe('counters', () => {
  it('delete ممنوع', async () => {
    await seedStudent('s1', 1);
    await assertFails(deleteDoc(doc(as('adminA'), `centers/${A}/counters/students`)));
  });
});
