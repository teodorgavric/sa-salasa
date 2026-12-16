import 'package:flutter/material.dart';
import 'package:sa_salasa/data/sample_data.dart';
import 'package:sa_salasa/models/category_model.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/services/id_generator.dart';

class ProductsProvider with ChangeNotifier {
  final List<ProductModel> _products = List.of(SampleData.products);

  List<ProductModel> get allProducts => List.unmodifiable(_products);

  List<CategoryModel> get categories => SampleData.categories;

  CategoryModel? findCategoryById(String categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) return category;
    }
    return null;
  }

  ProductModel? findById(String productId) {
    for (final product in _products) {
      if (product.id == productId) return product;
    }
    return null;
  }

  List<ProductModel> findByCategory(String categoryId) =>
      _products.where((p) => p.category == categoryId).toList();

  List<ProductModel> findBySalas(String salasId) =>
      _products.where((p) => p.salasId == salasId).toList();

  // Pretraga po nazivu i opisu, bez obzira na velika i mala slova.
  // onlySalasIds ograničava rezultate na date salaše (npr. odobrene).
  List<ProductModel> search(
    String text, {
    String? category,
    Set<String>? onlySalasIds,
  }) {
    final query = text.trim().toLowerCase();
    return _products.where((p) {
      if (onlySalasIds != null && !onlySalasIds.contains(p.salasId)) {
        return false;
      }
      if (category != null && p.category != category) return false;
      if (query.isEmpty) return true;
      return p.name.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
    }).toList();
  }

  List<ProductModel> latestProducts(int limit, {Set<String>? onlySalasIds}) {
    final sorted =
        _products
            .where(
              (p) => onlySalasIds == null || onlySalasIds.contains(p.salasId),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  Future<ProductModel> addProduct({
    required String salasId,
    required String name,
    required String category,
    required String description,
    required double price,
    required int quantity,
    required String unit,
    String imageUrl = '',
  }) async {
    final product = ProductModel(
      id: IdGenerator.next('p'),
      salasId: salasId,
      name: name.trim(),
      category: category,
      description: description.trim(),
      price: price,
      quantity: quantity,
      unit: unit.trim(),
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    _products.add(product);
    notifyListeners();
    return product;
  }

  Future<void> updateProduct(ProductModel product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return;
    _products[index] = product;
    notifyListeners();
  }

  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  // Poruka za prvu stavku za koju nema dovoljno na lageru; null ako ima svega.
  String? stockProblem(List<OrderItem> items) {
    for (final item in items) {
      final product = findById(item.productId);
      if (product == null) {
        return '"${item.productName}" više nije u ponudi.';
      }
      if (product.quantity < item.quantity) {
        return 'Nema dovoljno proizvoda "${product.name}": traženo '
            '${item.quantity}, na stanju ${product.quantity}.';
      }
    }
    return null;
  }

  // Umanjuje stanje posle porudžbine; ne ide ispod nule.
  Future<void> decreaseQuantity(String productId, int amount) async {
    final product = findById(productId);
    if (product == null) return;
    final newQuantity = (product.quantity - amount).clamp(0, product.quantity);
    await updateProduct(product.copyWith(quantity: newQuantity));
  }
}
