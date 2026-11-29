// هجرة الصفوف (بند 4): تحويل نص الصف الحر القديم في الطلاب والمجموعات لقيمة من
// القايمة الموحدة. لازم تتشغل قبل نشر firestore.rules الجديدة.
//
// الاستخدام (من مجلد firebase/tools بعد npm install):
//   GOOGLE_APPLICATION_CREDENTIALS=key.json node migrate-grades.js --project <id>
//       -> dry-run: بيطبع بس اللي هيتغير، ومبيكتبش حاجة.
//   ... node migrate-grades.js --project <id> --apply
//       -> بيكتب التحويلات الواضحة بس. اللي مش واضح بيتسيب زي ما هو.
//   ... node migrate-grades.js --project <id> --apply --clear-unmapped
//       -> كمان بيفضّي الصف الغامض (الأدمن يختاره بعدين من القايمة).
//
// بيتخطى المستندات اللي صفها سليم أصلًا أو فاضي. آمن يتشغل أكتر من مرة.

const { mapLegacyGrade, GRADES } = require('./grade-mapper');

function arg(name) {
  const i = process.argv.indexOf(`--${name}`);
  return i === -1 ? null : (process.argv[i + 1] ?? true);
}
const has = (name) => process.argv.includes(`--${name}`);

async function main() {
  const project = arg('project');
  if (!project || project === true) {
    console.error('لازم --project <firebase-project-id>');
    process.exit(2);
  }
  const apply = has('apply');
  const clearUnmapped = has('clear-unmapped');

  const admin = require('firebase-admin');
  admin.initializeApp({ projectId: project });
  const db = admin.firestore();

  const stats = { checked: 0, ok: 0, changed: 0, unmapped: 0 };
  const unmapped = [];
  const writes = [];

  for (const kind of ['students', 'groups']) {
    const snap = await db.collectionGroup(kind).get();
    for (const doc of snap.docs) {
      // بس centers/{c}/students|groups.
      if (doc.ref.parent.parent?.parent?.id !== 'centers') continue;
      stats.checked += 1;
      const current = doc.get('grade');
      if (current === undefined || current === '' || GRADES.includes(current)) {
        stats.ok += 1;
        continue;
      }
      const mapped = typeof current === 'string' ? mapLegacyGrade(current) : null;
      if (mapped === null) {
        stats.unmapped += 1;
        unmapped.push(`${doc.ref.path}  "${current}"`);
        if (clearUnmapped) writes.push({ ref: doc.ref, grade: '' });
        continue;
      }
      stats.changed += 1;
      console.log(`${doc.ref.path}: "${current}" -> "${mapped}"`);
      writes.push({ ref: doc.ref, grade: mapped });
    }
  }

  if (unmapped.length > 0) {
    console.log(`\nمش واضحة (${unmapped.length}) — ${clearUnmapped ? 'هتتفضّى' : 'هتتسيب'}:`);
    unmapped.forEach((u) => console.log(`  ${u}`));
  }
  console.log(`\nاتفحص ${stats.checked} | سليم ${stats.ok} | هيتحوّل ${stats.changed} | غامض ${stats.unmapped}`);

  if (!apply) {
    console.log('dry-run: مفيش كتابة. زوّد --apply للتنفيذ.');
    return;
  }
  for (let i = 0; i < writes.length; i += 400) {
    const batch = db.batch();
    for (const w of writes.slice(i, i + 400)) batch.update(w.ref, { grade: w.grade });
    await batch.commit();
  }
  console.log(`اتكتب ${writes.length} مستند.`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
