// نسخ اسم المعلم على المجموعات القديمة (group.teacherName)، عشان الطالب يشوفه في
// "مجموعات صفي" (الطالب مبيقراش members). المجموعات الجديدة بتتملي أوتوماتيك.
//
// الاستخدام (من مجلد firebase/tools بعد npm install):
//   GOOGLE_APPLICATION_CREDENTIALS=key.json node backfill-teacher-names.js --project <id>
//       -> dry-run: بيطبع بس اللي هيتغير.
//   ... node backfill-teacher-names.js --project <id> --apply
//
// بيتخطى المجموعات اللي فيها اسم أصلًا. آمن يتشغل أكتر من مرة.

function arg(name) {
  const i = process.argv.indexOf(`--${name}`);
  return i === -1 ? null : (process.argv[i + 1] ?? true);
}

async function main() {
  const project = arg('project');
  if (!project || project === true) {
    console.error('لازم --project <firebase-project-id>');
    process.exit(2);
  }
  const apply = process.argv.includes('--apply');

  const admin = require('firebase-admin');
  admin.initializeApp({ projectId: project });
  const db = admin.firestore();

  const names = new Map(); // "centerId/uid" -> name
  const writes = [];
  const snap = await db.collectionGroup('groups').get();
  for (const doc of snap.docs) {
    const center = doc.ref.parent.parent;
    if (center?.parent?.id !== 'centers' || doc.get('teacherName')) continue;
    const key = `${center.id}/${doc.get('teacherId')}`;
    if (!names.has(key)) {
      const member = await center.collection('members').doc(doc.get('teacherId')).get();
      names.set(key, member.get('name') ?? '');
    }
    const name = names.get(key);
    if (!name) continue;
    console.log(`${doc.ref.path}: "${name}"`);
    writes.push({ ref: doc.ref, name });
  }

  console.log(`\nهيتحدّث ${writes.length} مجموعة.`);
  if (!apply) {
    console.log('dry-run: مفيش كتابة. زوّد --apply للتنفيذ.');
    return;
  }
  for (let i = 0; i < writes.length; i += 400) {
    const batch = db.batch();
    for (const w of writes.slice(i, i + 400)) batch.update(w.ref, { teacherName: w.name });
    await batch.commit();
  }
  console.log(`اتكتب ${writes.length} مستند.`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
