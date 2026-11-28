import 'package:flutter/material.dart';

/// Paleta de colores institucional para fintech y pagos seguros
class AppColors {
  // Fondos primarios y secundarios
  static const Color background = Color(0xFF0F172A);      // Slate 900
  static const Color surface = Color(0xFF1E293B);         // Slate 800
  static const Color surfaceLight = Color(0xFF334155);    // Slate 700
  static const Color cardBorder = Color(0xFF475569);      // Slate 600

  // Colores de acento e identidad
  static const Color primary = Color(0xFF0EA5E9);         // Sky 500
  static const Color primaryLight = Color(0xFF38BDF8);    // Sky 400
  static const Color primaryDark = Color(0xFF0284C7);     // Sky 600
  static const Color accent = Color(0xFF06B6D4);          // Cyan 500

  // Estados
  static const Color success = Color(0xFF10B981);         // Emerald 500
  static const Color successBg = Color(0xFF064E3B);
  static const Color warning = Color(0xFFF59E0B);         // Amber 500
  static const Color warningBg = Color(0xFF78350F);
  static const Color error = Color(0xFFEF4444);           // Red 500
  static const Color errorBg = Color(0xFF7F1D1D);
  static const Color pending = Color(0xFF6366F1);         // Indigo 500

  // Textos
  static const Color textPrimary = Color(0xFFF8FAFC);     // Slate 50
  static const Color textSecondary = Color(0xFF94A3B8);   // Slate 400
  static const Color textMuted = Color(0xFF64748B);       // Slate 500

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0EA5E9), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
