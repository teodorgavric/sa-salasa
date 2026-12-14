import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.buttonLabel,
    this.onButtonPressed,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.creamCard,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: AppColors.lightPrimary),
            ),
            const SizedBox(height: 20),
            TitlesTextWidget(label: title),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              SubtitleTextWidget(label: subtitle!),
            ],
            if (buttonLabel != null && onButtonPressed != null) ...[
              const SizedBox(height: 24),
              PrimaryButton(label: buttonLabel!, onPressed: onButtonPressed),
            ],
          ],
        ),
      ),
    );
  }
}
