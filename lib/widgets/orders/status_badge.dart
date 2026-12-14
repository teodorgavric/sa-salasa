import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/order_model.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final OrderStatus status;

  static Color colorFor(OrderStatus status) => switch (status) {
    OrderStatus.newOrder => AppColors.statusNew,
    OrderStatus.accepted => AppColors.statusAccepted,
    OrderStatus.ready => AppColors.statusReady,
    OrderStatus.completed => AppColors.statusCompleted,
    OrderStatus.rejected => AppColors.statusRejected,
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
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
