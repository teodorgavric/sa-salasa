import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/category_model.dart';
import 'package:sa_salasa/models/product_model.dart';

// Slika proizvoda koja popunjava roditelja; bez slike prikazuje
// krem pozadinu sa ikonicom kategorije.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, this.iconSize = 48});

  final ProductModel product;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.creamCard,
      child: Center(
        child: Icon(
          CategoryModel.iconFor(product.category),
          size: iconSize,
          color: AppColors.lightPrimary.withValues(alpha: 0.6),
        ),
      ),
    );
    if (product.imageUrl.isEmpty) return placeholder;

    // FancyShimmerImage traži konkretne dimenzije.
    return LayoutBuilder(
      builder: (context, constraints) => FancyShimmerImage(
        imageUrl: product.imageUrl,
        width: constraints.maxWidth,
        height: constraints.maxHeight,
        boxFit: BoxFit.cover,
        errorWidget: placeholder,
      ),
    );
  }
}
