import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/widgets/orders/status_badge.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.salasName,
    this.buyerName,
    this.onTap,
  });

  final OrderModel order;
  final String salasName;
  // Prikazuje se u porudžbinama salaša.
  final String? buyerName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TitlesTextWidget(
                      label:
                          'Porudžbina ${AppConstants.shortOrderNumber(order.id)}',
                      fontSize: 16,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 6),
              if (buyerName != null)
                _IconText(icon: Icons.person_outline, text: buyerName!)
              else
                _IconText(icon: Icons.agriculture_outlined, text: salasName),
              const SizedBox(height: 2),
              _IconText(
                icon: Icons.schedule,
                text: AppConstants.formatDateTime(order.createdAt),
              ),
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SubtitleTextWidget(
                      label: AppConstants.plural(
                        order.items.length,
                        'stavka',
                        'stavke',
                        'stavki',
                      ),
                      fontSize: 14,
                    ),
                  ),
                  TitlesTextWidget(
                    label: AppConstants.formatPrice(order.totalPrice),
                    fontSize: 17,
                    color: AppColors.lightPrimary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.lightText),
        const SizedBox(width: 6),
        Expanded(
          child: SubtitleTextWidget(label: text, fontSize: 14, maxLines: 1),
        ),
      ],
    );
  }
}
