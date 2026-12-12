import 'package:flutter/material.dart';
import 'package:sa_salasa/models/cart_item_model.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/providers/products_provider.dart';

class CartProvider with ChangeNotifier {
  // Ključ je id proizvoda.
  final Map<String, CartItemModel> _items = {};

  // Korpa može da sadrži proizvode samo jednog salaša.
  String? _cartSalasId;

  Map<String, CartItemModel> get items => Map.unmodifiable(_items);
  String? get cartSalasId => _cartSalasId;
  bool get isEmpty => _items.isEmpty;

  int get totalItems =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  bool isInCart(String productId) => _items.containsKey(productId);

  // Vraća false (i ne dodaje) ako je proizvod sa drugog salaša.
  Future<bool> addToCart(ProductModel product) async {
    if (_cartSalasId != null && _cartSalasId != product.salasId) {
      return false;
    }
    if (_items.containsKey(product.id)) {
      await increaseQuantity(product);
      return true;
    }
    if (product.isSoldOut) return true;
    _items[product.id] = CartItemModel(
      id: 'c${DateTime.now().microsecondsSinceEpoch}',
      productId: product.id,
      quantity: 1,
    );
    _cartSalasId = product.salasId;
    notifyListeners();
    return true;
  }

  // Prazni korpu pa dodaje proizvod sa novog salaša.
  Future<void> replaceCartWith(ProductModel product) async {
    _items.clear();
    _cartSalasId = null;
    await addToCart(product);
    notifyListeners();
  }

  // Ne dozvoljava više od stanja na lageru.
  Future<void> increaseQuantity(ProductModel product) async {
    final item = _items[product.id];
    if (item == null || item.quantity >= product.quantity) return;
    _items[product.id] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
  }

  // Najmanja količina je 1; za uklanjanje služi removeItem.
  Future<void> decreaseQuantity(String productId) async {
    final item = _items[productId];
    if (item == null || item.quantity <= 1) return;
    _items[productId] = item.copyWith(quantity: item.quantity - 1);
    notifyListeners();
  }

  Future<void> removeItem(String productId) async {
    _items.remove(productId);
    if (_items.isEmpty) _cartSalasId = null;
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items.clear();
    _cartSalasId = null;
    notifyListeners();
  }

  double getTotal(ProductsProvider productsProvider) {
    var total = 0.0;
    for (final item in _items.values) {
      final product = productsProvider.findById(item.productId);
      if (product != null) total += product.price * item.quantity;
    }
    return total;
  }
}
