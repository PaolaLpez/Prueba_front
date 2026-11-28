import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Badge visual para estados de transacciones (EXITOSA, PENDIENTE, RECHAZADA)
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    IconData icon;
    String label = status.toUpperCase();

    if (label.contains('EXITOSA') || label == '00' || label == 'APROBADA') {
      bg = AppColors.successBg.withOpacity(0.35);
      text = AppColors.success;
      icon = Icons.check_circle_rounded;
      label = 'EXITOSA';
    } else if (label.contains('PENDIENTE') || label == '01' || label == '02') {
      bg = AppColors.warningBg.withOpacity(0.35);
      text = AppColors.warning;
      icon = Icons.schedule_rounded;
      label = 'PENDIENTE';
    } else {
      bg = AppColors.errorBg.withOpacity(0.35);
      text = AppColors.error;
      icon = Icons.cancel_rounded;
      label = '-1';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: text.withOpacity(0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: text, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: text,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
