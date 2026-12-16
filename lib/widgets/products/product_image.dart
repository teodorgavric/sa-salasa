import 'dart:io';

import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/foundation.dart';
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
    return ImageFromSource(
      source: product.imageUrl,
      placeholder: CategoryPlaceholder(
        categoryId: product.category,
        iconSize: iconSize,
      ),
    );
  }
}

class CategoryPlaceholder extends StatelessWidget {
  const CategoryPlaceholder({
    super.key,
    required this.categoryId,
    this.iconSize = 48,
  });

  final String categoryId;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.creamCard,
      child: Center(
        child: Icon(
          CategoryModel.iconFor(categoryId),
          size: iconSize,
          color: AppColors.lightPrimary.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

// Prikazuje sliku iz mrežne adrese, blob adrese (web) ili lokalne putanje
// (samo van weba). Ako slike nema ili ne može da se učita, prikazuje
// placeholder.
class ImageFromSource extends StatelessWidget {
  const ImageFromSource({
    super.key,
    required this.source,
    required this.placeholder,
  });

  final String source;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return placeholder;

    Widget onError(BuildContext context, Object error, StackTrace? stack) =>
        placeholder;

    if (source.startsWith('http://') || source.startsWith('https://')) {
      // FancyShimmerImage traži konkretne dimenzije.
      return LayoutBuilder(
        builder: (context, constraints) => FancyShimmerImage(
          imageUrl: source,
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          boxFit: BoxFit.cover,
          errorWidget: placeholder,
        ),
      );
    }
    // Na webu image_picker vraća blob adresu.
    if (source.startsWith('blob:')) {
      return Image.network(source, fit: BoxFit.cover, errorBuilder: onError);
    }
    if (kIsWeb) return placeholder;
    return Image.file(File(source), fit: BoxFit.cover, errorBuilder: onError);
  }
}
