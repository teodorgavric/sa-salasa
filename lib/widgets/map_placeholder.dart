import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

// Okvir za mapu; prava mapa (OpenStreetMap) dolazi u KT3.
class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({
    super.key,
    this.height = 200,
    this.label = 'Mapa salaša',
    this.subtitle,
  });

  final double height;
  final String label;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightPrimary.withValues(alpha: 0.25),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.map_outlined,
              size: 48,
              color: AppColors.lightPrimary.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 8),
            TitlesTextWidget(label: label, fontSize: 16),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              SubtitleTextWidget(label: subtitle!, fontSize: 13),
            ],
          ],
        ),
      ),
    );
  }
}
