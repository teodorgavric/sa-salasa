import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/category_model.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? Colors.white : AppColors.lightPrimary;
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      avatar: Icon(category.icon, size: 18, color: color),
      label: Text(category.name),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.darkText,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
