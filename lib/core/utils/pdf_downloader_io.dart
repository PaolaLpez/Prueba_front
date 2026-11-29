import 'dart:io';

/// Implementación para plataformas móviles Android / iOS / Desktop
String? downloadPdfFile(List<int> bytes, String filename) {
  // Lista de ubicaciones públicas accesibles para el usuario
  final candidateDirs = [
    Directory('/storage/emulated/0/Download'),
    Directory('/storage/emulated/0/Descargas'),
    Directory('/sdcard/Download'),
    Directory('/sdcard/Descargas'),
  ];

  for (final dir in candidateDirs) {
    try {
      if (dir.existsSync()) {
        final file = File('${dir.path}/$filename');
        file.writeAsBytesSync(bytes, flush: true);
        return file.path;
      }
    } catch (_) {}
  }

  // Fallback si no tiene permisos en carpeta pública: guardar en almacenamiento del dispositivo
  try {
    final tempDir = Directory.systemTemp;
    final file = File('${tempDir.path}/$filename');
    file.writeAsBytesSync(bytes, flush: true);
    return file.path;
  } catch (_) {
    return null;
  }
}
