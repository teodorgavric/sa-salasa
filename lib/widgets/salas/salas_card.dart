import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class SalasCard extends StatelessWidget {
  const SalasCard({
    super.key,
    required this.salas,
    required this.productCount,
    this.onTap,
  });

  final SalasModel salas;
  final int productCount;
  final VoidCallback? onTap;

  String get _productLabel {
    // 1, 21, 31... proizvod; ostalo proizvoda (11 je izuzetak).
    final isSingular = productCount % 10 == 1 && productCount % 100 != 11;
    return '$productCount ${isSingular ? 'proizvod' : 'proizvoda'}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.agriculture,
                  color: AppColors.lightPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitlesTextWidget(
                      label: salas.name,
                      fontSize: 16,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.lightText,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: SubtitleTextWidget(
                            label: '${salas.city} · $_productLabel',
                            fontSize: 13,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (salas.offersPickup)
                          const _ServiceInfo(
                            icon: Icons.storefront_outlined,
                            label: 'Preuzimanje',
                          ),
                        if (salas.offersDelivery)
                          const _ServiceInfo(
                            icon: Icons.local_shipping_outlined,
                            label: 'Dostava',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.lightText),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceInfo extends StatelessWidget {
  const _ServiceInfo({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.lightPrimary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.lightPrimary),
        ),
      ],
    );
  }
}
