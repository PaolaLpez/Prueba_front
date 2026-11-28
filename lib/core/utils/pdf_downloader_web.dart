// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Descarga el archivo PDF directamente en el navegador del usuario
void downloadPdfFile(List<int> bytes, String filename) {
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', filename)
    ..click();
  html.Url.revokeObjectUrl(url);
}
