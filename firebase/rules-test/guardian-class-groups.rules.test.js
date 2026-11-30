// ولي الأمر يقرا (list) مجموعات صف الطفل المختار (linkedUsers.sid) النشطة بس.
//  - الطفل المختار يتغيّر من ولي الأمر نفسه لطفل مربوط بيه guardian نشط (العدّاد زي ما هو).
//  - صف تاني / سنتر تاني / ربط unlinked أو ناقص = مرفوض. مسار الطالب زي ما هو.
// التشغيل:  cd firebase/rules-test && npm test   (محتاج Java للـ Emulator)

const { describe, it, before, after, beforeEach } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const { doc, collection, getDocs, setDoc, updateDoc, query, where, Timestamp } = require('firebase/firestore');

const A = 'centerA';
const B = 'centerB';
const G1 = 'الصف الأول الثانوي';
const G2 = 'الصف الثاني الثانوي';
const G3 = 'الصف الثالث الثانوي';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();

const group = (c, grade, over = {}) => ({
  centerId: c, name: 'جبر', subject: 'رياضة', grade, teacherId: 'teacherA',
  teacherName: 'أ. محمد', assistantIds: [], room: '1', monthlyFee: 10000, slots: [],
  studentIds: [], status: 'active', createdAt: Timestamp.now(), createdBy: 'adminA', ...over,
});

const student = (c, no, grade) => ({
  centerId: c, studentNo: no, fullName: 'طفل', searchKey: 'طفل', phone: '01011112222',
  grade, groupIds: [], status: 'active', createdAt: Timestamp.now(), createdBy: 'adminA',
});

async function putLink(db, c, uid, sid, kind, status = 'active') {
  await setDoc(doc(db, `centers/${c}/studentLinks/${uid}_${sid}`), {
    centerId: c, uid, studentId: sid, kind, status, inviteCode: 'CODE0001',
    ...(kind === 'guardian' ? { relation: 'أب' } : {}), createdAt: Timestamp.now(), createdBy: uid,
  });
}

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (p, data) => setDoc(doc(db, p), data);
    for (const c of [A, B]) {
      await put(`centers/${c}`, { name: 'مركز', year: 2026, createdBy: 'adminA', lateAfterMinutes: 15 });
      await put(`centers/${c}/members/adminA`, { role: 'admin', name: 'Admin', active: true, createdBy: 'adminA' });
      await put(`centers/${c}/groups/g1`, group(c, G1));
      await put(`centers/${c}/groups/g2`, group(c, G2));
      await put(`centers/${c}/groups/g3`, group(c, G3));
      await put(`centers/${c}/groups/gOld`, group(c, G1, { status: 'archived' }));
    }
    await put(`centers/${A}/students/s1`, student(A, 1, G1));
    await put(`centers/${A}/students/s2`, student(A, 2, G2));
    await put(`centers/${A}/students/sNoGrade`, student(A, 3, ''));
    await put(`centers/${A}/students/sOld`, student(A, 4, G3));
    await put(`centers/${B}/students/sB`, student(B, 5, G3));

    // gu1: طفلين نشطين (G1, G2) + طفل unlinked (G3)، والمختار الحالي s1.
    await putLink(db, A, 'gu1', 's1', 'guardian');
    await putLink(db, A, 'gu1', 's2', 'guardian');
    await putLink(db, A, 'gu1', 'sOld', 'guardian', 'unlinked');
    await put(`centers/${A}/linkedUsers/gu1`, { count: 2, sid: 's1' });
    // gu2: مختار طفل unlinked.
    await putLink(db, A, 'gu2', 'sOld', 'guardian', 'unlinked');
    await put(`centers/${A}/linkedUsers/gu2`, { count: 0, sid: 'sOld' });
    // gu3: طفل من غير صف.
    await putLink(db, A, 'gu3', 'sNoGrade', 'guardian');
    await put(`centers/${A}/linkedUsers/gu3`, { count: 1, sid: 'sNoGrade' });
    // gu4: ربط في سنتر B بس.
    await putLink(db, B, 'gu4', 'sB', 'guardian');
    await put(`centers/${B}/linkedUsers/gu4`, { count: 1, sid: 'sB' });
    // gu5: مفيش linkedUsers خالص.
    // stu1: حساب طالب.
    await putLink(db, A, 'stu1', 's1', 'student');
    await put(`centers/${A}/linkedUsers/stu1`, { count: 1, sid: 's1' });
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

const classQ = (db, c, grade) => query(
  collection(db, `centers/${c}/groups`), where('status', '==', 'active'), where('grade', '==', grade));
const luRef = (db, c, u) => doc(db, `centers/${c}/linkedUsers/${u}`);

describe('ولي الأمر يعمل list لمجموعات صف الطفل المختار', () => {
  it('مسموح لصف الطفل المختار', async () => {
    const snap = await assertSucceeds(getDocs(classQ(as('gu1'), A, G1)));
    if (snap.size !== 1) throw new Error(`expected 1 group, got ${snap.size}`);
  });
  it('مرفوض لصف طفل تاني لسه ما اتختارش', async () => {
    await assertFails(getDocs(classQ(as('gu1'), A, G2)));
  });
  it('مرفوض لصف مفيش طفل نشط فيه', async () => {
    await assertFails(getDocs(classQ(as('gu1'), A, G3)));
  });
  it('مرفوض من غير فلتر الصف أو الحالة', async () => {
    const col = collection(as('gu1'), `centers/${A}/groups`);
    await assertFails(getDocs(col));
    await assertFails(getDocs(query(col, where('status', '==', 'active'))));
    await assertFails(getDocs(query(col, where('grade', '==', G1))));
  });
  it('مرفوض للمجموعات غير النشطة', async () => {
    await assertFails(getDocs(query(
      collection(as('gu1'), `centers/${A}/groups`), where('status', '==', 'archived'), where('grade', '==', G1))));
  });
  it('مرفوض لسنتر تاني (ما عندوش ربط فيه)', async () => {
    await assertFails(getDocs(classQ(as('gu1'), B, G1)));
    await assertFails(getDocs(classQ(as('gu4'), A, G3)));
  });
  it('مسموح لولي أمر سنتر B في سنتر B بس لصف طفله', async () => {
    await assertSucceeds(getDocs(classQ(as('gu4'), B, G3)));
    await assertFails(getDocs(classQ(as('gu4'), B, G1)));
  });
  it('مرفوض لو الربط unlinked', async () => {
    await assertFails(getDocs(classQ(as('gu2'), A, G3)));
  });
  it('مرفوض من غير linkedUsers', async () => {
    await assertFails(getDocs(classQ(as('gu5'), A, G1)));
  });
  it('مرفوض لو الطفل من غير صف', async () => {
    await assertFails(getDocs(classQ(as('gu3'), A, '')));
  });
  it('مرفوض لغير مسجّل دخول', async () => {
    await assertFails(getDocs(classQ(env.unauthenticatedContext().firestore(), A, G1)));
  });
});

describe('اختيار الطفل (linkedUsers.sid)', () => {
  it('ولي الأمر يختار طفل تاني مربوط بيه، وبعدها يقرا صفه', async () => {
    await assertSucceeds(setDoc(luRef(as('gu1'), A, 'gu1'), { sid: 's2' }, { merge: true }));
    await assertSucceeds(getDocs(classQ(as('gu1'), A, G2)));
    await assertFails(getDocs(classQ(as('gu1'), A, G1)));
  });
  it('مرفوض يختار طفل ربطه unlinked', async () => {
    await assertFails(setDoc(luRef(as('gu1'), A, 'gu1'), { sid: 'sOld' }, { merge: true }));
  });
  it('مرفوض يختار طفل مش مربوط بيه', async () => {
    await assertFails(setDoc(luRef(as('gu1'), A, 'gu1'), { sid: 'sB' }, { merge: true }));
    await assertFails(setDoc(luRef(as('gu1'), A, 'gu1'), { sid: 's3' }, { merge: true }));
  });
  it('مرفوض يغيّر العدّاد مع الاختيار', async () => {
    await assertFails(updateDoc(luRef(as('gu1'), A, 'gu1'), { sid: 's2', count: 5 }));
  });
  it('مرفوض يختار من حساب شخص تاني', async () => {
    await assertFails(setDoc(luRef(as('gu2'), A, 'gu1'), { sid: 's2' }, { merge: true }));
  });
  it('الطالب مايقدرش يغيّر sid بالطريقة دي (kind student)', async () => {
    await assertFails(setDoc(luRef(as('stu1'), A, 'stu1'), { sid: 's2' }, { merge: true }));
  });
  it('مرفوض يضيف حقل تاني', async () => {
    await assertFails(setDoc(luRef(as('gu1'), A, 'gu1'), { sid: 's2', extra: 1 }, { merge: true }));
  });
});

describe('مسار الطالب زي ما هو', () => {
  it('الطالب يقرا صفه بس', async () => {
    await assertSucceeds(getDocs(classQ(as('stu1'), A, G1)));
    await assertFails(getDocs(classQ(as('stu1'), A, G2)));
  });
  it('الأدمن يقرا القايمة كلها', async () => {
    await assertSucceeds(getDocs(collection(as('adminA'), `centers/${A}/groups`)));
  });
});
