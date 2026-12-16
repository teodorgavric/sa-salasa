import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/salas_model.dart';

class SalasStatusBadge extends StatelessWidget {
  const SalasStatusBadge({super.key, required this.status});

  final SalasStatus status;

  static String labelFor(SalasStatus status) => switch (status) {
    SalasStatus.pending => 'Na čekanju',
    SalasStatus.approved => 'Odobren',
    SalasStatus.rejected => 'Odbijen',
  };

  static Color colorFor(SalasStatus status) => switch (status) {
    SalasStatus.pending => AppColors.statusNew,
    SalasStatus.approved => AppColors.statusCompleted,
    SalasStatus.rejected => AppColors.statusRejected,
  };

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        labelFor(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
