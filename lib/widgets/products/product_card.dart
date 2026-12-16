import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/widgets/products/product_image.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.salasName,
    this.onTap,
  });

  final ProductModel product;
  final String salasName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // U gridu (ograničena visina) slika zauzima preostali prostor,
        // a u listi bez ograničenja ima odnos 4:3.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final image = Stack(
              fit: StackFit.expand,
              children: [
                ProductImage(product: product),
                if (product.isSoldOut)
                  const Positioned(top: 8, left: 8, child: _SoldOutLabel()),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (constraints.hasBoundedHeight)
                  Expanded(child: image)
                else
                  AspectRatio(aspectRatio: 4 / 3, child: image),
                _details(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _details() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitlesTextWidget(label: product.name, fontSize: 15, maxLines: 1),
          const SizedBox(height: 2),
          SubtitleTextWidget(label: salasName, fontSize: 13, maxLines: 1),
          const SizedBox(height: 6),
          SubtitleTextWidget(
            label:
                '${AppConstants.formatPrice(product.price)} / ${product.unit}',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.lightPrimary,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class _SoldOutLabel extends StatelessWidget {
  const _SoldOutLabel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Rasprodato',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
