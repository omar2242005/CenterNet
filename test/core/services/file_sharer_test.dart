import 'dart:convert';
import 'dart:typed_data';

import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/services/file_sharer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('encodeCsv', () {
    test('بيبدأ بـ UTF-8 BOM عشان Excel يقرا العربي', () {
      final bytes = FileSharer.encodeCsv('أ');
      expect(bytes.sublist(0, 3), <int>[0xEF, 0xBB, 0xBF]);
    });

    test('العربي بيترمّز UTF-8 ويرجع زي ما هو', () {
      const text = 'اسم الطالب,كريم حسن\r\n';
      final bytes = FileSharer.encodeCsv(text);
      expect(utf8.decode(bytes.sublist(3)), text);
    });
  });

  group('shareCsv', () {
    test('بيمرر البايتات والاسم ونوع الملف للـ share', () async {
      Uint8List? sentBytes;
      String? sentName;
      String? sentMime;
      String? sentTitle;
      final sharer = FileSharer(
        share: ({required bytes, required fileName, required mimeType, title}) async {
          sentBytes = bytes;
          sentName = fileName;
          sentMime = mimeType;
          sentTitle = title;
        },
      );

      await sharer.shareCsv(
        fileName: 'payments_202611.csv',
        content: 'a,b\r\n',
        title: 'كشف المدفوعات',
      );

      expect(sentName, 'payments_202611.csv');
      expect(sentMime, 'text/csv');
      expect(sentTitle, 'كشف المدفوعات');
      expect(sentBytes, FileSharer.encodeCsv('a,b\r\n'));
    });

    test('بيضيف .csv لو الاسم من غيرها', () async {
      String? sentName;
      final sharer = FileSharer(
        share: ({required bytes, required fileName, required mimeType, title}) async {
          sentName = fileName;
        },
      );
      await sharer.shareCsv(fileName: 'report', content: 'x');
      expect(sentName, 'report.csv');
    });

    test('فشل المشاركة بيتحوّل لـ Failure بعربي', () async {
      final sharer = FileSharer(
        share: ({required bytes, required fileName, required mimeType, title}) async {
          throw PlatformException(code: 'boom');
        },
      );
      expect(
        () => sharer.shareCsv(fileName: 'a.csv', content: 'x'),
        throwsA(
          isA<Failure>().having(
            (f) => f.message,
            'message',
            'تعذر تصدير الملف. حاول مرة أخرى.',
          ),
        ),
      );
    });
  });
}
