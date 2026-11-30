// اختبارات Rules لحساب في أكتر من سنتر (معلم / طالب / ولي أمر).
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
  doc, collection, query, where, getDoc, getDocs, setDoc, updateDoc,
  writeBatch, serverTimestamp, increment, arrayUnion, arrayRemove, Timestamp,
} = require('firebase/firestore');

const A = 'centerA';
const B = 'centerB';
const future = (days) => Timestamp.fromMillis(Date.now() + days * 86400000);

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (p, data) => setDoc(doc(db, p), data);
    for (const [c, admin] of [[A, 'adminA'], [B, 'adminB']]) {
      await put(`centers/${c}`, { name: `center ${c}`, year: 2026, createdBy: admin, lateAfterMinutes: 15 });
      await put(`centers/${c}/members/${admin}`, { role: 'admin', name: admin, active: true, createdBy: admin });
      await put(`centers/${c}/students/s1`, { fullName: 'أحمد' });
    }
    await put(`centers/${A}/members/teacher1`, { role: 'teacher', name: 'T', active: true, createdBy: 'teacher1' });
    await put('users/teacher1', {
      name: 'T', email: 't@x.com', phone: '', accountType: 'teacher', centerId: A, createdBy: 'teacher1',
    });
    await put('users/stu1', {
      name: 'S', email: 's@x.com', phone: '', accountType: 'student', centerId: A, centerIds: [A], createdBy: 'stu1',
    });
    await put('inviteCodes/TEACHERB', {
      centerId: B, kind: 'staff', role: 'teacher', v: 2, expiresAt: future(3), usedBy: null, createdBy: 'adminB',
    });
    await put('inviteCodes/ASSISTB1', {
      centerId: B, kind: 'staff', role: 'assistant', v: 2, expiresAt: future(3), usedBy: null, createdBy: 'adminB',
    });
    await put('inviteCodes/STUDENTB', {
      centerId: B, kind: 'student', studentId: 's1', v: 2, expiresAt: future(3), usedBy: null, createdBy: 'adminB',
    });
    // ربط نشط للطالب في A.
    await put(`centers/${A}/studentLinks/stu1_s1`, {
      centerId: A, uid: 'stu1', studentId: 's1', kind: 'student', status: 'active',
      inviteCode: 'X', createdBy: 'stu1',
    });
    await put(`centers/${A}/linkedUsers/stu1`, { count: 1, sid: 's1' });
    // ربط موقوف: count = 0.
    await put(`centers/${B}/linkedUsers/stu1`, { count: 0, sid: 's1' });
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

describe('users.centerIds', () => {
  it('صاحب الحساب يضيف سنتر لقايمته ويبدّل الحالي', async () => {
    const db = as('stu1');
    await assertSucceeds(updateDoc(doc(db, 'users/stu1'), { centerIds: arrayUnion(B), centerId: B }));
    await assertSucceeds(updateDoc(doc(db, 'users/stu1'), { centerIds: arrayRemove(B), centerId: A }));
  });

  it('centerIds لازم تبقى list وبحد أقصى 30', async () => {
    const db = as('stu1');
    await assertFails(updateDoc(doc(db, 'users/stu1'), { centerIds: 'centerB' }));
    const many = Array.from({ length: 31 }, (_, i) => `c${i}`);
    await assertFails(updateDoc(doc(db, 'users/stu1'), { centerIds: many }));
  });

  it('حقل غريب لسه مرفوض', async () => {
    await assertFails(updateDoc(doc(as('stu1'), 'users/stu1'), { centers: ['x'] }));
  });

  it('مفيش حد يعدّل قايمة حد تاني', async () => {
    await assertFails(updateDoc(doc(as('teacher1'), 'users/stu1'), { centerIds: [B] }));
  });

  it('إضافة سنتر للقايمة مبتدّيش أي صلاحية عليه', async () => {
    const db = as('stu1');
    await assertSucceeds(updateDoc(doc(db, 'users/stu1'), { centerIds: arrayUnion(B), centerId: B }));
    await assertFails(getDoc(doc(db, `centers/${B}`)));
    await assertFails(getDoc(doc(db, `centers/${B}/students/s1`)));
    await assertFails(getDocs(collection(db, `centers/${B}/members`)));
  });
});

describe('معلم في أكتر من سنتر', () => {
  const accept = (uid, code, centerId, role = 'teacher') => {
    const db = as(uid);
    const b = writeBatch(db);
    b.update(doc(db, `inviteCodes/${code}`), { usedBy: uid });
    b.set(doc(db, `centers/${centerId}/members/${uid}`), {
      role, name: 'T', active: true, createdBy: uid, inviteCode: code,
    });
    b.update(doc(db, `users/${uid}`), { centerId, centerIds: arrayUnion(A, centerId), updatedAt: serverTimestamp() });
    return b.commit();
  };

  it('معلم عضو في A يقبل كود معلم من B ويقرا السنتريْن', async () => {
    await assertSucceeds(accept('teacher1', 'TEACHERB', B));
    const db = as('teacher1');
    await assertSucceeds(getDoc(doc(db, `centers/${A}`)));
    await assertSucceeds(getDoc(doc(db, `centers/${B}`)));
    await assertSucceeds(getDoc(doc(db, `centers/${B}/members/teacher1`)));
  });

  it('الكود بيتستخدم مرة واحدة والدور من الكود', async () => {
    await assertSucceeds(accept('teacher1', 'TEACHERB', B));
    await assertFails(accept('teacher1', 'TEACHERB', B));
  });

  it('مينفعش يعدّي كود سنتر B على عضوية في A', async () => {
    const db = as('teacher1');
    const b = writeBatch(db);
    b.update(doc(db, 'inviteCodes/TEACHERB'), { usedBy: 'teacher1' });
    b.set(doc(db, `centers/${A}/members/teacher1x`), {
      role: 'teacher', name: 'T', active: true, createdBy: 'teacher1', inviteCode: 'TEACHERB',
    });
    await assertFails(b.commit());
  });

  it('عضويته في A متتأثرش بعضوية B (عزل الأدوار)', async () => {
    await assertSucceeds(accept('teacher1', 'TEACHERB', B));
    const db = as('teacher1');
    await assertFails(updateDoc(doc(db, `centers/${B}`), { name: 'x' }));
    await assertFails(getDocs(collection(db, `centers/${B}/students`)));
  });
});

describe('اسم السنتر للطالب وولي الأمر', () => {
  it('ربط نشط في السنتر: يقرا اسم السنتر', async () => {
    await assertSucceeds(getDoc(doc(as('stu1'), `centers/${A}`)));
  });

  it('ربط موقوف (count = 0) أو من غير ربط: لا', async () => {
    await assertFails(getDoc(doc(as('stu1'), `centers/${B}`)));
    await assertFails(getDoc(doc(as('nobody'), `centers/${A}`)));
  });

  it('الربط ميدّيش قراءة قايمة الأعضاء ولا تعديل السنتر', async () => {
    const db = as('stu1');
    await assertFails(getDocs(collection(db, `centers/${A}/members`)));
    await assertFails(updateDoc(doc(db, `centers/${A}`), { name: 'x' }));
  });
});

describe('طالب مربوط في أكتر من سنتر', () => {
  const linkB = () => {
    const db = as('stu1');
    const b = writeBatch(db);
    b.update(doc(db, 'inviteCodes/STUDENTB'), { usedBy: 'stu1' });
    b.set(doc(db, `centers/${B}/studentLinks/stu1_s1`), {
      centerId: B, uid: 'stu1', studentId: 's1', kind: 'student', status: 'active',
      inviteCode: 'STUDENTB', createdAt: serverTimestamp(), createdBy: 'stu1',
    });
    b.set(doc(db, `centers/${B}/linkedUsers/stu1`), { count: increment(1), sid: 's1' }, { merge: true });
    b.update(doc(db, 'users/stu1'), { centerId: B, centerIds: arrayUnion(A, B), updatedAt: serverTimestamp() });
    return b.commit();
  };

  it('يربط في سنتر تاني بكود، وقايمته فيها السنتريْن', async () => {
    await assertSucceeds(linkB());
    const db = as('stu1');
    const snapA = await assertSucceeds(
      getDocs(query(collection(db, `centers/${A}/studentLinks`), where('uid', '==', 'stu1'))));
    const snapB = await assertSucceeds(
      getDocs(query(collection(db, `centers/${B}/studentLinks`), where('uid', '==', 'stu1'))));
    if (snapA.size !== 1 || snapB.size !== 1) throw new Error('كل سنتر فيه ربط واحد');
    await assertSucceeds(getDoc(doc(db, `centers/${A}/students/s1`)));
    await assertSucceeds(getDoc(doc(db, `centers/${B}/students/s1`)));
    await assertSucceeds(getDoc(doc(db, `centers/${B}`)));
  });

  it('قراءة روابط حد تاني في أي سنتر مرفوضة', async () => {
    await assertSucceeds(linkB());
    await assertFails(
      getDocs(query(collection(as('teacher1'), `centers/${A}/studentLinks`), where('uid', '==', 'stu1'))));
  });
});
