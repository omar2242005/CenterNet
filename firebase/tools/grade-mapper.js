// تحويل نص الصف الحر القديم لقيمة من قايمة الصفوف الموحدة (بند 4).
// نقي (من غير Firebase) عشان يتختبر. القايمة لازم تطابق firestore.rules و
// lib/core/utils/school_grades.dart (grades.parity.test.js بيضمن ده).

const GRADES = [
  'الصف الأول الابتدائي', 'الصف الثاني الابتدائي', 'الصف الثالث الابتدائي',
  'الصف الرابع الابتدائي', 'الصف الخامس الابتدائي', 'الصف السادس الابتدائي',
  'الصف الأول الإعدادي', 'الصف الثاني الإعدادي', 'الصف الثالث الإعدادي',
  'الصف الأول الثانوي', 'الصف الثاني الثانوي', 'الصف الثالث الثانوي',
];

const ORDINALS = ['الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس'];
const STAGES = { primary: 'الابتدائي', prep: 'الإعدادي', secondary: 'الثانوي' };
const MAX_ORDINAL = { primary: 6, prep: 3, secondary: 3 };

const ARABIC_DIGITS = '٠١٢٣٤٥٦٧٨٩';

/** تطبيع: أرقام لاتينية، حذف التشكيل والتطويل، توحيد الهمزات والياء والتاء المربوطة. */
function normalize(raw) {
  return String(raw ?? '')
    .replace(/[٠-٩]/g, (d) => String(ARABIC_DIGITS.indexOf(d)))
    .replace(/[\u064B-\u065F\u0670\u0640]/g, '')
    .replace(/[أإآ]/g, 'ا')
    .replace(/[ىئ]/g, 'ي')
    .replace(/ؤ/g, 'و')
    .replace(/ة/g, 'ه')
    .replace(/[^\u0621-\u064A0-9\s]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

// الكلمات (بعد التطبيع) اللي بتدل على رقم الصف.
const ORDINAL_WORDS = [
  ['اول', 'اولي', 'اوله', 'الاول', 'الاولي', '1'],
  ['تاني', 'ثاني', 'ثانيه', 'تانيه', 'التاني', 'الثاني', 'الثانيه', 'التانيه', '2'],
  ['تالت', 'ثالث', 'ثالثه', 'تالته', 'التالت', 'الثالث', 'الثالثه', 'التالته', '3'],
  ['رابع', 'رابعه', 'الرابع', 'الرابعه', '4'],
  ['خامس', 'خامسه', 'الخامس', 'الخامسه', '5'],
  ['سادس', 'سادسه', 'السادس', 'السادسه', '6'],
];

// الكلمات اللي بتدل على المرحلة. "ثانوي/ثانويه" مرحلة، و"ثاني/ثانيه" رقم: مختلفين.
const STAGE_WORDS = {
  primary: ['ابتدايي', 'ابتدائي', 'ابتدايه', 'الابتدايي', 'الابتدائي', 'ابتدا'],
  prep: ['اعدادي', 'اعداديه', 'الاعدادي', 'الاعداديه', 'اعدادى', 'اعداد'],
  secondary: ['ثانوي', 'ثانويه', 'الثانوي', 'الثانويه', 'ثانويه عامه', 'ثانوي عام', 'ث'],
};

/**
 * @returns {string|null} صف من GRADES، أو '' لو الأصل فاضي،
 * أو null لو مش قادر أحدد (لازم الأدمن يراجعه).
 */
function mapLegacyGrade(raw) {
  // الفاضي يتحدد من الأصل: نص زي "x" بيتشال في التطبيع لكن مش فاضي ومينفعش
  // يتمسح بصمت، لازم يتراجع (null).
  if (String(raw ?? '').trim() === '') return '';
  const text = normalize(raw);
  if (GRADES.includes(String(raw))) return String(raw); // سليم أصلًا

  // "الصف" كلمة زيادة؛ بنشيلها وبنفصل "ال" الملصقة.
  const tokens = text.split(' ').filter((t) => t && t !== 'الصف' && t !== 'صف');

  const stages = new Set();
  const numbers = new Set();
  for (const t of tokens) {
    for (const [stage, words] of Object.entries(STAGE_WORDS)) {
      if (words.includes(t)) stages.add(stage);
    }
    ORDINAL_WORDS.forEach((words, i) => {
      if (words.includes(t)) numbers.add(i);
    });
  }
  if (stages.size !== 1 || numbers.size !== 1) return null;
  const [stage] = stages;
  const [n] = numbers;
  if (n + 1 > MAX_ORDINAL[stage]) return null;
  return `الصف ${ORDINALS[n]} ${STAGES[stage]}`;
}

module.exports = { GRADES, normalize, mapLegacyGrade };
