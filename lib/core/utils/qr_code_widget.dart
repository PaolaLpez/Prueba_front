import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Generador y widget puro de Códigos QR (ISO/IEC 18004, Modo Byte, ECC Nivel M, Versiones 1-12)
/// Sin dependencias externas, optimizado para renderizar URIs otpauth:// de Google Authenticator.
class QrMatrixGenerator {
  // Tabla ECC Nivel M: [numBlocksTotal, eccCodewordsPerBlock] para versiones 1..12
  static const List<List<int>> _eccTableM = [
    [1, 10], // V1:  26 total -> 16 data + 10 ecc
    [1, 16], // V2:  44 total -> 28 data + 16 ecc
    [1, 26], // V3:  70 total -> 44 data + 26 ecc
    [2, 18], // V4:  100 total -> 2x(32 data + 18 ecc)
    [2, 24], // V5:  134 total -> 2x(43 data + 24 ecc)
    [4, 16], // V6:  172 total -> 4x(27 data + 16 ecc)
    [4, 18], // V7:  196 total -> 4x(31 data + 18 ecc)
    [4, 22], // V8:  242 total -> 2x38 + 2x39 + 4x22 ecc
    [5, 22], // V9:  292 total -> 3x36 + 2x37 + 5x22 ecc
    [5, 26], // V10: 346 total -> 4x43 + 1x44 + 5x26 ecc
    [5, 30], // V11: 404 total -> 1x50 + 4x51 + 5x30 ecc
    [8, 22], // V12: 466 total -> 6x36 + 2x37 + 8x22 ecc
  ];

  // Capacidad máxima de bytes en Modo Byte (ECC M) para versiones 1..12
  static const List<int> _maxBytesM = [
    14, // V1
    26, // V2
    42, // V3
    62, // V4
    84, // V5
    106, // V6
    122, // V7
    152, // V8
    180, // V9
    213, // V10
    251, // V11
    287, // V12
  ];

  final int version;
  final int size;
  late final List<List<bool>> modules;
  late final List<List<bool>> _isFunction;

  QrMatrixGenerator._(this.version) : size = version * 4 + 17 {
    modules = List.generate(size, (_) => List<bool>.filled(size, false));
    _isFunction = List.generate(size, (_) => List<bool>.filled(size, false));
  }

  /// Genera la matriz booleana del código QR para una cadena UTF-8 (ECC Nivel M)
  static QrMatrixGenerator encodeText(String text) {
    final dataBytes = Uint8List.fromList(utf8.encode(text));

    int version = -1;
    for (int v = 1; v <= _maxBytesM.length; v++) {
      if (dataBytes.length <= _maxBytesM[v - 1]) {
        version = v;
        break;
      }
    }
    if (version == -1) {
      throw ArgumentError('Texto demasiado largo para QR v1..12 (${dataBytes.length} bytes)');
    }

    final qr = QrMatrixGenerator._(version);
    qr._drawFunctionPatterns();

    final allCodewords = qr._buildCodewords(dataBytes);
    qr._drawCodewords(allCodewords);

    // Probar las 8 máscaras estándar y elegir la de menor penalización
    int bestMask = 0;
    int minPenalty = 1 << 30;
    for (int mask = 0; mask < 8; mask++) {
      qr._applyMask(mask);
      qr._drawFormatBits(mask);
      final penalty = qr._getPenaltyScore();
      if (penalty < minPenalty) {
        minPenalty = penalty;
        bestMask = mask;
      }
      qr._applyMask(mask); // Revertir
    }

    qr._applyMask(bestMask);
    qr._drawFormatBits(bestMask);
    return qr;
  }

  void _setFunctionModule(int x, int y, bool isDark) {
    modules[y][x] = isDark;
    _isFunction[y][x] = true;
  }

  void _drawFunctionPatterns() {
    // 1. Patrones de temporización (Timing patterns)
    for (int i = 0; i < size; i++) {
      _setFunctionModule(6, i, i % 2 == 0);
      _setFunctionModule(i, 6, i % 2 == 0);
    }

    // 2. Tres patrones de búsqueda (Finder patterns) + separadores
    _drawFinderPattern(3, 3);
    _drawFinderPattern(size - 4, 3);
    _drawFinderPattern(3, size - 4);

    // 3. Patrones de alineación (Alignment patterns)
    final alignPos = _getAlignmentPatternPositions();
    for (int i = 0; i < alignPos.length; i++) {
      for (int j = 0; j < alignPos.length; j++) {
        // Omitir los 3 esquineros donde están los Finder patterns
        if ((i == 0 && j == 0) ||
            (i == 0 && j == alignPos.length - 1) ||
            (i == alignPos.length - 1 && j == 0)) {
          continue;
        }
        _drawAlignmentPattern(alignPos[i], alignPos[j]);
      }
    }

    // 4. Reservar bits de formato (y módulo oscuro fijo)
    _drawFormatBits(0);
    _drawVersion();
  }

  void _drawFinderPattern(int x, int y) {
    for (int dy = -4; dy <= 4; dy++) {
      for (int dx = -4; dx <= 4; dx++) {
        final xx = x + dx;
        final yy = y + dy;
        if (xx >= 0 && xx < size && yy >= 0 && yy < size) {
          final dist = max(dx.abs(), dy.abs());
          _setFunctionModule(xx, yy, dist != 2 && dist != 4);
        }
      }
    }
  }

  void _drawAlignmentPattern(int x, int y) {
    for (int dy = -2; dy <= 2; dy++) {
      for (int dx = -2; dx <= 2; dx++) {
        final dist = max(dx.abs(), dy.abs());
        _setFunctionModule(x + dx, y + dy, dist != 1);
      }
    }
  }

  List<int> _getAlignmentPatternPositions() {
    if (version == 1) return [];
    final numAlign = version ~/ 7 + 2;
    final step = (version == 32)
        ? 26
        : ((version * 4 + numAlign * 2 + 1) ~/ (numAlign * 2 - 2)) * 2;
    final result = <int>[6];
    for (int pos = size - 7; result.length < numAlign; pos -= step) {
      result.insert(1, pos);
    }
    return result;
  }

  void _drawFormatBits(int mask) {
    // ECC Level M => format bits indicator = 0 (00)
    const eccFormatBits = 0;
    final data = (eccFormatBits << 3) | mask;
    int rem = data;
    for (int i = 0; i < 10; i++) {
      rem = (rem << 1) ^ ((rem >> 9) * 0x537);
    }
    final bits = ((data << 10) | rem) ^ 0x5412;

    for (int i = 0; i <= 5; i++) {
      _setFunctionModule(8, i, _getBit(bits, i));
    }
    _setFunctionModule(8, 7, _getBit(bits, 6));
    _setFunctionModule(8, 8, _getBit(bits, 7));
    _setFunctionModule(7, 8, _getBit(bits, 8));
    for (int i = 9; i < 15; i++) {
      _setFunctionModule(14 - i, 8, _getBit(bits, i));
    }

    for (int i = 0; i < 8; i++) {
      _setFunctionModule(size - 1 - i, 8, _getBit(bits, i));
    }
    for (int i = 8; i < 15; i++) {
      _setFunctionModule(8, size - 15 + i, _getBit(bits, i));
    }
    _setFunctionModule(8, size - 8, true); // Dark module
  }

  void _drawVersion() {
    if (version < 7) return;
    int rem = version;
    for (int i = 0; i < 12; i++) {
      rem = (rem << 1) ^ ((rem >> 11) * 0x1F25);
    }
    final bits = (version << 12) | rem;
    for (int i = 0; i < 18; i++) {
      final bit = _getBit(bits, i);
      final a = size - 11 + i % 3;
      final b = i ~/ 3;
      _setFunctionModule(a, b, bit);
      _setFunctionModule(b, a, bit);
    }
  }

  int _getNumRawDataModules() {
    int count = 0;
    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        if (!_isFunction[y][x]) count++;
      }
    }
    return count;
  }

  Uint8List _buildCodewords(Uint8List dataBytes) {
    final rawCodewords = _getNumRawDataModules() ~/ 8;
    final eccInfo = _eccTableM[version - 1];
    final numBlocks = eccInfo[0];
    final blockEccLen = eccInfo[1];
    final numDataCodewords = rawCodewords - blockEccLen * numBlocks;

    // Construir flujo de bits (Modo Byte: 0100 + longitud + datos + terminador + padding)
    final bitBuffer = <int>[];
    void appendBits(int val, int len) {
      for (int i = len - 1; i >= 0; i--) {
        bitBuffer.add((val >> i) & 1);
      }
    }

    appendBits(4, 4); // Byte mode
    final charCountBits = version <= 9 ? 8 : 16;
    appendBits(dataBytes.length, charCountBits);
    for (final b in dataBytes) {
      appendBits(b, 8);
    }

    final dataCapacityBits = numDataCodewords * 8;
    // Terminador (hasta 4 ceros)
    final terminatorLen = min(4, dataCapacityBits - bitBuffer.length);
    appendBits(0, terminatorLen);

    // Completar byte
    while (bitBuffer.length % 8 != 0) {
      bitBuffer.add(0);
    }

    // Relleno alternado 0xEC, 0x11
    int padByte = 0xEC;
    while (bitBuffer.length < dataCapacityBits) {
      appendBits(padByte, 8);
      padByte = padByte == 0xEC ? 0x11 : 0xEC;
    }

    final dataCodewords = Uint8List(numDataCodewords);
    for (int i = 0; i < numDataCodewords; i++) {
      int val = 0;
      for (int b = 0; b < 8; b++) {
        val = (val << 1) | bitBuffer[i * 8 + b];
      }
      dataCodewords[i] = val;
    }

    // Dividir en bloques e intercalar datos + ECC (Reed-Solomon)
    final numShortBlocks = numBlocks - (rawCodewords % numBlocks);
    final shortBlockLen = rawCodewords ~/ numBlocks;
    final rsDiv = _reedSolomonComputeDivisor(blockEccLen);

    final dataBlocks = <Uint8List>[];
    final eccBlocks = <Uint8List>[];
    int k = 0;
    for (int i = 0; i < numBlocks; i++) {
      final datLen = shortBlockLen - blockEccLen + (i < numShortBlocks ? 0 : 1);
      final dat = dataCodewords.sublist(k, k + datLen);
      k += datLen;
      final ecc = _reedSolomonComputeRemainder(dat, rsDiv);
      dataBlocks.add(dat);
      eccBlocks.add(ecc);
    }

    final result = <int>[];
    final maxDataLen = shortBlockLen - blockEccLen + (numShortBlocks < numBlocks ? 1 : 0);
    for (int i = 0; i < maxDataLen; i++) {
      for (int j = 0; j < dataBlocks.length; j++) {
        if (i < dataBlocks[j].length) {
          result.add(dataBlocks[j][i]);
        }
      }
    }
    for (int i = 0; i < blockEccLen; i++) {
      for (int j = 0; j < eccBlocks.length; j++) {
        result.add(eccBlocks[j][i]);
      }
    }
    return Uint8List.fromList(result);
  }

  void _drawCodewords(Uint8List data) {
    int i = 0; // Índice en bits
    for (int right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5;
      for (int vert = 0; vert < size; vert++) {
        for (int j = 0; j < 2; j++) {
          final x = right - j;
          final upward = ((right + 1) & 2) == 0;
          final y = upward ? size - 1 - vert : vert;
          if (!_isFunction[y][x] && i < data.length * 8) {
            modules[y][x] = _getBit(data[i >> 3], 7 - (i & 7));
            i++;
          }
        }
      }
    }
  }

  void _applyMask(int mask) {
    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        if (_isFunction[y][x]) continue;
        bool invert;
        switch (mask) {
          case 0:
            invert = (x + y) % 2 == 0;
            break;
          case 1:
            invert = y % 2 == 0;
            break;
          case 2:
            invert = x % 3 == 0;
            break;
          case 3:
            invert = (x + y) % 3 == 0;
            break;
          case 4:
            invert = (x ~/ 3 + y ~/ 2) % 2 == 0;
            break;
          case 5:
            invert = (x * y) % 2 + (x * y) % 3 == 0;
            break;
          case 6:
            invert = ((x * y) % 2 + (x * y) % 3) % 2 == 0;
            break;
          case 7:
            invert = ((x + y) % 2 + (x * y) % 3) % 2 == 0;
            break;
          default:
            invert = false;
        }
        if (invert) {
          modules[y][x] = !modules[y][x];
        }
      }
    }
  }

  int _getPenaltyScore() {
    int result = 0;

    // 1. Filas y columnas adyacentes del mismo color
    for (int y = 0; y < size; y++) {
      bool runColor = false;
      int runX = 0;
      for (int x = 0; x < size; x++) {
        if (modules[y][x] == runColor) {
          runX++;
          if (runX == 5) {
            result += 3;
          } else if (runX > 5) {
            result++;
          }
        } else {
          runColor = modules[y][x];
          runX = 1;
        }
      }
    }
    for (int x = 0; x < size; x++) {
      bool runColor = false;
      int runY = 0;
      for (int y = 0; y < size; y++) {
        if (modules[y][x] == runColor) {
          runY++;
          if (runY == 5) {
            result += 3;
          } else if (runY > 5) {
            result++;
          }
        } else {
          runColor = modules[y][x];
          runY = 1;
        }
      }
    }

    // 2. Bloques 2x2 del mismo color
    for (int y = 0; y < size - 1; y++) {
      for (int x = 0; x < size - 1; x++) {
        final c = modules[y][x];
        if (c == modules[y][x + 1] && c == modules[y + 1][x] && c == modules[y + 1][x + 1]) {
          result += 3;
        }
      }
    }

    // 3. Proporción módulos oscuros
    int dark = 0;
    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        if (modules[y][x]) dark++;
      }
    }
    final total = size * size;
    final k = ((dark * 20 - total * 10).abs() + total - 1) ~/ total - 1;
    result += max(0, k) * 10;
    return result;
  }

  static Uint8List _reedSolomonComputeDivisor(int degree) {
    final result = Uint8List(degree);
    result[degree - 1] = 1;
    int root = 1;
    for (int i = 0; i < degree; i++) {
      for (int j = 0; j < result.length; j++) {
        result[j] = _reedSolomonMultiply(result[j], root);
        if (j + 1 < result.length) {
          result[j] ^= result[j + 1];
        }
      }
      root = _reedSolomonMultiply(root, 0x02);
    }
    return result;
  }

  static Uint8List _reedSolomonComputeRemainder(Uint8List data, Uint8List divisor) {
    final result = Uint8List(divisor.length);
    for (final b in data) {
      final factor = b ^ result[0];
      for (int i = 0; i < result.length - 1; i++) {
        result[i] = result[i + 1];
      }
      result[result.length - 1] = 0;
      for (int i = 0; i < result.length; i++) {
        result[i] ^= _reedSolomonMultiply(divisor[i], factor);
      }
    }
    return result;
  }

  static int _reedSolomonMultiply(int x, int y) {
    int z = 0;
    for (int i = 7; i >= 0; i--) {
      z = (z << 1) ^ ((z >> 7) * 0x11D);
      z ^= ((y >> i) & 1) * x;
    }
    return z & 0xFF;
  }

  static bool _getBit(int x, int i) => ((x >> i) & 1) != 0;
}

/// Widget visual de Código QR nítido listo para ser escaneado por Google Authenticator
class QrCodeWidget extends StatelessWidget {
  final String data;
  final double size;
  final Color backgroundColor;
  final Color moduleColor;

  const QrCodeWidget({
    super.key,
    required this.data,
    this.size = 180,
    this.backgroundColor = Colors.white,
    this.moduleColor = const Color(0xFF0F172A),
  });

  @override
  Widget build(BuildContext context) {
    final qr = QrMatrixGenerator.encodeText(data);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _QrPainter(qr: qr, moduleColor: moduleColor),
        size: Size.square(size - 20),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final QrMatrixGenerator qr;
  final Color moduleColor;

  _QrPainter({required this.qr, required this.moduleColor});

  @override
  void paint(Canvas canvas, Size size) {
    const quietZone = 4;
    final totalModules = qr.size + quietZone * 2;
    final moduleSize = size.width / totalModules;
    final paint = Paint()
      ..color = moduleColor
      ..style = PaintingStyle.fill;

    for (int y = 0; y < qr.size; y++) {
      for (int x = 0; x < qr.size; x++) {
        if (qr.modules[y][x]) {
          canvas.drawRect(
            Rect.fromLTWH(
              (x + quietZone) * moduleSize,
              (y + quietZone) * moduleSize,
              moduleSize + 0.35,
              moduleSize + 0.35,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.qr.version != qr.version || oldDelegate.moduleColor != moduleColor;
}
