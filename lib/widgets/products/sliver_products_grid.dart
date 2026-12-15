import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/screens/inner_screen/product_details_screen.dart';
import 'package:sa_salasa/widgets/products/product_card.dart';

// Mreža ProductCard-ova (2 kolone) za CustomScrollView;
// dodir na karticu otvara detalje proizvoda.
class SliverProductsGrid extends StatelessWidget {
  const SliverProductsGrid({super.key, required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    final salasProvider = context.watch<SalasProvider>();
    return SliverDynamicHeightGridView(
      itemCount: products.length,
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      builder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          salasName: salasProvider.findById(product.salasId)?.name ?? '',
          onTap: () => Navigator.of(context)
              .pushNamed(ProductDetailsScreen.routeName, arguments: product.id),
        );
      },
    );
  }
}
