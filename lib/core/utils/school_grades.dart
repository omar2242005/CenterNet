/// قايمة الصفوف الدراسية الموحدة (مصدر الحقيقة الوحيد في الـ Dart).
///
/// * القيمة المخزنة في `grade` (للطالب وللمجموعة) هي نص الصف العربي نفسه،
///   فمفيش تغيير في شكل البيانات، والقايمة نفسها لازم تفضل مطابقة 1:1 لقايمة
///   `validGrade` في `firestore.rules` ولقايمة `firebase/tools/grade-mapper.js`
///   (بتاعة سكربت الهجرة). `firebase/tools/grades.parity.test.js` بيفشل لو
///   اختلفوا، فأي تعديل هنا لازم يتعمل في التلاتة.
/// * النص الفاضي `''` معناه "لسه مش محدد": الطالب اللي سجّل بنفسه بيبدأ كده
///   (`Student.isPendingCompletion`)، والمجموعة الصف فيها اختياري.
/// * الترتيب هنا هو ترتيب ظهورها في الـ Dropdown.
abstract final class SchoolGrades {
  static const List<String> all = <String>[
    // الابتدائي
    'الصف الأول الابتدائي',
    'الصف الثاني الابتدائي',
    'الصف الثالث الابتدائي',
    'الصف الرابع الابتدائي',
    'الصف الخامس الابتدائي',
    'الصف السادس الابتدائي',
    // الإعدادي
    'الصف الأول الإعدادي',
    'الصف الثاني الإعدادي',
    'الصف الثالث الإعدادي',
    // الثانوي
    'الصف الأول الثانوي',
    'الصف الثاني الثانوي',
    'الصف الثالث الثانوي',
  ];

  /// القيمة الفاضية المسموحة (لسه مش محدد).
  static const String none = '';

  /// true لو [value] صف من القايمة بالظبط (من غير trim ولا تطبيع، زي الـ Rules).
  static bool isValid(String value) => all.contains(value);

  /// true لو [value] فاضي أو صف من القايمة.
  static bool isValidOrEmpty(String value) => value == none || isValid(value);

  /// القيمة اللي تتحط كـ selected في الـ Dropdown: [value] لو من القايمة،
  /// وإلا null (بيانات قديمة نص حر لسه ماتهاجرتش، فالـ Dropdown يبدأ فاضي
  /// بدل ما يرمي assertion).
  static String? selectable(String value) => isValid(value) ? value : null;
}
