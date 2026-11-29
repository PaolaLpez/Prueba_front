// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Descarga el archivo PDF directamente en el navegador del usuario
String? downloadPdfFile(List<int> bytes, String filename) {
  try {
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
    return filename;
  } catch (_) {
    return null;
  }
}
