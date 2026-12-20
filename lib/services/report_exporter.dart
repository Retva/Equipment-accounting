import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Сохраняет отчёт как документ Word (.doc) и открывает системный шаринг.
class ReportExporter {
  ReportExporter._();

  static Future<File> saveWordDocument({
    required String title,
    required String body,
  }) async {
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final safeName = title
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(' ', '_');
    final dir = await getApplicationDocumentsDirectory();
    final reportsDir = Directory('${dir.path}/reports');
    if (!await reportsDir.exists()) {
      await reportsDir.create(recursive: true);
    }

    final file = File('${reportsDir.path}/Otchet_${safeName}_$stamp.doc');
    final html = _toWordHtml(title: title, body: body);
    await file.writeAsString(html, flush: true);
    return file;
  }

  static Future<File> exportAndShare({
    required String title,
    required String body,
  }) async {
    final file = await saveWordDocument(title: title, body: body);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/msword')],
        subject: title,
        text: 'Отчёт «$title» готов. Можно открыть в Word или сохранить.',
      ),
    );
    return file;
  }

  static String _toWordHtml({required String title, required String body}) {
    String esc(String value) => value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');

    final lines = body
        .split('\n')
        .map((line) => '<p>${esc(line).isEmpty ? '&nbsp;' : esc(line)}</p>')
        .join('\n');

    return '''
<html xmlns:o="urn:schemas-microsoft-com:office:office"
      xmlns:w="urn:schemas-microsoft-com:office:word"
      xmlns="http://www.w3.org/TR/REC-html40">
<head>
<meta charset="utf-8">
<title>${esc(title)}</title>
<!--[if gte mso 9]>
<xml>
  <w:WordDocument>
    <w:View>Print</w:View>
  </w:WordDocument>
</xml>
<![endif]-->
<style>
  body { font-family: Arial, sans-serif; font-size: 12pt; color: #111; }
  h1 { font-size: 18pt; margin-bottom: 12pt; }
  p { margin: 0 0 6pt 0; line-height: 1.35; }
</style>
</head>
<body>
<h1>${esc(title)}</h1>
$lines
</body>
</html>
''';
  }
}
