import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

abstract final class CsvExport {
  static void download({
    required String fileName,
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    final buffer = StringBuffer();

    buffer.writeln(headers.map(_escape).join(','));

    for (final row in rows) {
      buffer.writeln(row.map(_escape).join(','));
    }

    final bytes = utf8.encode(buffer.toString());
    final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
