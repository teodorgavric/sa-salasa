import 'package:flutter/material.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onSeeAll});

  final String title;
  // Ako je null, dugme "Vidi sve" se ne prikazuje.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TitlesTextWidget(label: title, fontSize: 18, maxLines: 1),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('Vidi sve')),
      ],
    );
  }
}
