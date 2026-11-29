import 'dart:convert';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import '../errors/failure.dart';

/// مشاركة ملف مبني في الذاكرة (واتساب، Drive، إيميل، حفظ...) من خلال شيت
/// المشاركة بتاع النظام.
///
/// المشاركة الفعلية بتتم عن طريق باراميتر `share` في الـ constructor،
/// وبيتبدل في الاختبار (زي `WhatsAppLauncher`). ترميز الـ CSV دالة static
/// نقية.
class FileSharer {
  FileSharer({ShareBytesFn? share}) : _share = share ?? _platformShare;

  final ShareBytesFn _share;

  /// علامة UTF-8 BOM: من غيرها Excel على ويندوز بيعرض العربي حروف مكسورة.
  static const String utf8Bom = '\uFEFF';

  /// نص الـ CSV ← بايتات UTF-8 بالـ BOM.
  static Uint8List encodeCsv(String content) =>
      Uint8List.fromList(utf8.encode('$utf8Bom$content'));

  /// بيفتح شيت المشاركة بملف CSV اسمه [fileName] (بيتضاف `.csv` لو ناقص).
  /// بيرمي [Failure] بعربي لو المشاركة فشلت.
  Future<void> shareCsv({
    required String fileName,
    required String content,
    String? title,
  }) async {
    final name = fileName.toLowerCase().endsWith('.csv')
        ? fileName
        : '$fileName.csv';
    try {
      await _share(
        bytes: encodeCsv(content),
        fileName: name,
        mimeType: 'text/csv',
        title: title,
      );
    } on Failure {
      rethrow;
    } on Exception catch (_) {
      throw const Failure.unknown(
        message: 'تعذر تصدير الملف. حاول مرة أخرى.',
      );
    }
  }

  static Future<void> _platformShare({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? title,
  }) async {
    // اسم الملف لازم يتبعت في fileNameOverrides: الـ name في XFile.fromData
    // بيتتجاهل على أغلب المنصات.
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile.fromData(bytes, mimeType: mimeType)],
        fileNameOverrides: <String>[fileName],
        title: title,
      ),
    );
  }
}

/// توقيع دالة المشاركة (بيتبدل في الاختبار).
typedef ShareBytesFn =
    Future<void> Function({
      required Uint8List bytes,
      required String fileName,
      required String mimeType,
      String? title,
    });
