import '../../../core/utils/cairo_time.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/payments_cubit.dart';

/// بناء كشف المدفوعات كنص CSV (دالة نقية، بتتختبر من غير جهاز ولا Firebase).
///
/// * صف لكل (طالب × مجموعة) في الشهر، بنفس ترتيب شاشة المدفوعات.
/// * المبالغ أرقام صافية بالجنيه (من غير "ج.م" ولا فاصل آلاف) عشان Excel
///   يجمعها. غير المدفوع: المدفوع = 0.
/// * كل الخلايا النصية بتتحمي من حقن المعادلات (CSV injection): أي نص بيبدأ
///   بـ `= + - @` بيتحط قبله `'` عشان Excel يعتبره نص مش معادلة.
/// * الفاصل `,` وآخر السطر `\r\n` (RFC 4180). الـ BOM بتضيفه خدمة المشاركة
///   وقت الترميز، مش هنا.
class PaymentsCsvBuilder {
  const PaymentsCsvBuilder._();

  /// عناوين الأعمدة بالترتيب.
  static List<String> headers(AppLocalizations l10n) => <String>[
    l10n.paymentsCsvStudentNo,
    l10n.paymentsCsvStudent,
    l10n.paymentsCsvGrade,
    l10n.paymentsCsvGroup,
    l10n.paymentsCsvMonth,
    l10n.paymentsCsvStatus,
    l10n.paymentsCsvDue,
    l10n.paymentsCsvPaid,
    l10n.paymentsCsvPaidOn,
    l10n.paymentsCsvNote,
  ];

  /// الكشف كامل (العناوين + [rows]) لشهر [year]/[month].
  ///
  /// الشهر بيتكتب اسمه ("نوفمبر 2026") وليس `2026-11`، لأن Excel بيحوّل
  /// `2026-11` لتاريخ ويعرضه "Nov-26".
  static String build(
    AppLocalizations l10n,
    List<PaymentRow> rows, {
    required int year,
    required int month,
  }) {
    final monthLabel = '${l10n.monthName('m$month')} $year';
    final lines = <String>[headers(l10n).map(escapeCell).join(',')];
    for (final r in rows) {
      final p = r.payment;
      final recordedAt = p?.recordedAt;
      lines.add(
        <String>[
          r.student.studentNo.toString(),
          escapeCell(r.student.fullName),
          escapeCell(r.student.grade),
          escapeCell(r.group.name),
          escapeCell(monthLabel),
          escapeCell(r.isPaid ? l10n.paymentsFilterPaid : l10n.paymentsFilterUnpaid),
          piastersToPlain(r.group.monthlyFee),
          piastersToPlain(p == null ? 0 : p.amount.round()),
          recordedAt == null ? '' : isoDate(toCairoWallTime(recordedAt)),
          escapeCell(p?.note ?? ''),
        ].join(','),
      );
    }
    return '${lines.join('\r\n')}\r\n';
  }

  /// 45000 ← "450" · 45050 ← "450.50" · 125000 ← "1250" · 0 ← "0".
  /// من غير فاصل آلاف، عشان الفاصلة متتلخبطش مع فاصل الـ CSV.
  static String piastersToPlain(int piasters) {
    final negative = piasters < 0;
    final abs = piasters.abs();
    final fraction = abs % 100;
    final body = fraction == 0
        ? '${abs ~/ 100}'
        : '${abs ~/ 100}.${fraction.toString().padLeft(2, '0')}';
    return negative ? '-$body' : body;
  }

  /// `yyyy-MM-dd` من قيم الـ DateTime زي ما هي (الـ caller يبعت وقت القاهرة).
  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// خلية نصية: حماية المعادلات، وبعدين تقفيل بين علامتين تنصيص لو فيها
  /// فاصلة أو تنصيص أو سطر جديد (والتنصيص بيتضاعف).
  static String escapeCell(String raw) {
    var v = raw;
    if (v.isNotEmpty && _formulaStarts.contains(v[0])) v = "'$v";
    if (v.contains(RegExp(r'[",\r\n]'))) {
      v = '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }

  static const Set<String> _formulaStarts = <String>{
    '=',
    '+',
    '-',
    '@',
    '\t',
    '\r',
  };
}
