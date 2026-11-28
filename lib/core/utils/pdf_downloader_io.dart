import 'dart:io';

/// Implementación para plataformas móviles / desktop
void downloadPdfFile(List<int> bytes, String filename) {
  try {
    final tempDir = Directory.systemTemp;
    final file = File('${tempDir.path}/$filename');
    file.writeAsBytesSync(bytes);
  } catch (_) {}
}
