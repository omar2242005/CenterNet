import 'package:center_net/features/payments/cubit/payments_cubit.dart';
import 'package:center_net/features/payments/models/payment.dart';
import 'package:center_net/features/payments/rules/payments_csv_builder.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../../helpers/pump_app.dart';
import '../cubit/payments_cubit_test.dart' show groupWithFee, studentWithGroups;
import '../helpers/fake_payments_repository.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  const header =
      'رقم الطالب,اسم الطالب,الصف,المجموعة,الشهر,الحالة,'
      'المطلوب (ج.م),المدفوع (ج.م),تاريخ الدفع,ملاحظة';

  PaymentRow row(
    String name,
    String groupName,
    int fee, {
    Payment? payment,
  }) {
    return PaymentRow(
      student: studentWithGroups('s1', name, ['g1']),
      group: groupWithFee('g1', groupName, fee),
      payment: payment,
    );
  }

  String build(List<PaymentRow> rows) =>
      PaymentsCsvBuilder.build(arL10n, rows, year: 2026, month: 11);

  group('build', () {
    test('عناوين الأعمدة بالترتيب، وكل سطر بينتهي بـ CRLF', () {
      final csv = build(const <PaymentRow>[]);
      expect(csv, '$header\r\n');
    });

    test('صف مدفوع وصف غير مدفوع', () {
      final csv = build([
        row('كريم حسن', 'رياضيات أ', 45000, payment: makePayment()),
        row('سارة علي', 'فيزياء', 30000),
      ]);
      expect(
        csv,
        '$header\r\n'
        '7,كريم حسن,الصف الأول,رياضيات أ,نوفمبر 2026,مدفوع,450,450,2026-11-01,\r\n'
        '7,سارة علي,الصف الأول,فيزياء,نوفمبر 2026,غير مدفوع,300,0,,\r\n',
      );
    });

    test('المدفوع الفعلي بيظهر حتى لو مختلف عن سعر المجموعة', () {
      final csv = build([
        row(
          'كريم حسن',
          'رياضيات أ',
          45000,
          payment: makePayment(amount: 40050),
        ),
      ]);
      // المطلوب 450 والمدفوع 400.50.
      expect(csv, contains(',مدفوع,450,400.50,'));
    });

    test('تاريخ الدفع بتوقيت القاهرة مش UTC', () {
      // 23:30 UTC يوم 1 نوفمبر = 01:30 يوم 2 نوفمبر في القاهرة (UTC+2).
      final late = Payment.fromMap('s1_g1_202611', <String, dynamic>{
        'centerId': 'c1',
        'studentId': 's1',
        'groupId': 'g1',
        'month': '202611',
        'amount': 45000,
        'status': 'paid',
        'note': '',
        'recordedBy': 'adminA',
        'recordedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1, 23, 30)),
      });
      final csv = build([row('كريم حسن', 'رياضيات أ', 45000, payment: late)]);
      expect(csv, contains(',2026-11-02,'));
    });

    test('دفعة من غير recordedAt (كاش) بتطلع تاريخ فاضي من غير ما تقع', () {
      final cached = Payment.fromMap('s1_g1_202611', <String, dynamic>{
        'centerId': 'c1',
        'studentId': 's1',
        'groupId': 'g1',
        'month': '202611',
        'amount': 45000,
        'status': 'paid',
        'note': '',
        'recordedBy': 'adminA',
      });
      final csv = build([row('كريم حسن', 'رياضيات أ', 45000, payment: cached)]);
      expect(csv, contains(',مدفوع,450,450,,\r\n'));
    });

    test('الدفعة الملغاة معتبرة غير مدفوع (الصف بيجي من الـ cubit كده)', () {
      // buildRows بيستبعد الملغاة، فالصف payment=null.
      final rows = PaymentsCubit.buildRows(
        [studentWithGroups('s1', 'كريم حسن', ['g1'])],
        [groupWithFee('g1', 'رياضيات أ', 45000)],
        [makePayment(cancelled: true)],
      );
      final csv = build(rows);
      expect(csv, contains(',غير مدفوع,450,0,,'));
    });

    test('الملاحظة بتتصدّر', () {
      final noted = Payment.fromMap('s1_g1_202611', <String, dynamic>{
        'centerId': 'c1',
        'studentId': 's1',
        'groupId': 'g1',
        'month': '202611',
        'amount': 45000,
        'status': 'paid',
        'note': 'دفع أخوه معاه',
        'recordedBy': 'adminA',
        'recordedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1)),
      });
      final csv = build([row('كريم حسن', 'رياضيات أ', 45000, payment: noted)]);
      expect(csv, endsWith(',2026-11-01,دفع أخوه معاه\r\n'));
    });
  });

  group('escapeCell', () {
    test('نص عادي زي ما هو', () {
      expect(PaymentsCsvBuilder.escapeCell('كريم حسن'), 'كريم حسن');
      expect(PaymentsCsvBuilder.escapeCell(''), '');
    });

    test('الفاصلة والتنصيص والسطر الجديد بيتقفلوا بين تنصيص', () {
      expect(PaymentsCsvBuilder.escapeCell('أ, ب'), '"أ, ب"');
      expect(PaymentsCsvBuilder.escapeCell('قال "تمام"'), '"قال ""تمام"""');
      expect(PaymentsCsvBuilder.escapeCell('سطر1\nسطر2'), '"سطر1\nسطر2"');
      expect(PaymentsCsvBuilder.escapeCell('سطر1\r\nسطر2'), '"سطر1\r\nسطر2"');
    });

    test('حماية حقن المعادلات: = + - @ بتتسبق بعلامة \'', () {
      expect(PaymentsCsvBuilder.escapeCell('=1+1'), "'=1+1");
      expect(PaymentsCsvBuilder.escapeCell('+201012345678'), "'+201012345678");
      expect(PaymentsCsvBuilder.escapeCell('-5'), "'-5");
      expect(PaymentsCsvBuilder.escapeCell('@SUM(A1)'), "'@SUM(A1)");
      expect(PaymentsCsvBuilder.escapeCell('\tx'), "'\tx");
    });

    test('معادلة فيها فاصلة: بتتحمي وبتتقفل', () {
      expect(
        PaymentsCsvBuilder.escapeCell('=HYPERLINK("http://x","y")'),
        '"\'=HYPERLINK(""http://x"",""y"")"',
      );
    });

    test('اسم بيحتوي = في النص بس مش في الأول مش بيتغيّر', () {
      expect(PaymentsCsvBuilder.escapeCell('a=b'), 'a=b');
    });
  });

  group('piastersToPlain', () {
    test('أمثلة', () {
      expect(PaymentsCsvBuilder.piastersToPlain(0), '0');
      expect(PaymentsCsvBuilder.piastersToPlain(45000), '450');
      expect(PaymentsCsvBuilder.piastersToPlain(45050), '450.50');
      expect(PaymentsCsvBuilder.piastersToPlain(45005), '450.05');
      expect(PaymentsCsvBuilder.piastersToPlain(125000), '1250'); // من غير فاصل
      expect(PaymentsCsvBuilder.piastersToPlain(50), '0.50');
      expect(PaymentsCsvBuilder.piastersToPlain(-500), '-5');
    });
  });
}
