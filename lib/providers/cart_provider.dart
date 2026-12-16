import 'package:flutter/material.dart';
import 'package:sa_salasa/models/cart_item_model.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/services/id_generator.dart';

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

  int quantityInCart(String productId) => _items[productId]?.quantity ?? 0;

  // Vraća false (i ne dodaje) ako je proizvod sa drugog salaša.
  // Ukupna količina u korpi ne prelazi stanje na lageru.
  Future<bool> addToCart(ProductModel product, {int quantity = 1}) async {
    if (_cartSalasId != null && _cartSalasId != product.salasId) {
      return false;
    }
    if (product.isSoldOut || quantity < 1) return true;
    final existing = _items[product.id];
    final newQuantity = ((existing?.quantity ?? 0) + quantity).clamp(
      1,
      product.quantity,
    );
    _items[product.id] =
        existing?.copyWith(quantity: newQuantity) ??
        CartItemModel(
          id: IdGenerator.next('c'),
          productId: product.id,
          quantity: newQuantity,
        );
    _cartSalasId = product.salasId;
    notifyListeners();
    return true;
  }

  // Prazni korpu pa dodaje proizvod sa novog salaša.
  Future<void> replaceCartWith(ProductModel product, {int quantity = 1}) async {
    _items.clear();
    _cartSalasId = null;
    await addToCart(product, quantity: quantity);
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

  // Poruka ako stavka ne može da se poruči (uklonjena, rasprodata,
  // ili je u korpi više nego na lageru); inače null.
  String? itemWarning(CartItemModel item, ProductsProvider productsProvider) {
    final product = productsProvider.findById(item.productId);
    if (product == null) return 'Proizvod više nije u ponudi.';
    if (product.isSoldOut) return 'Proizvod je u međuvremenu rasprodat.';
    if (item.quantity > product.quantity) {
      return 'Na stanju je samo ${product.quantity}. Smanjite količinu.';
    }
    return null;
  }

  bool hasWarnings(ProductsProvider productsProvider) =>
      _items.values.any((item) => itemWarning(item, productsProvider) != null);

  // Stavke porudžbine sa trenutnim nazivom i cenom proizvoda.
  List<OrderItem> toOrderItems(ProductsProvider productsProvider) {
    final result = <OrderItem>[];
    for (final item in _items.values) {
      final product = productsProvider.findById(item.productId);
      if (product == null) continue;
      result.add(
        OrderItem(
          productId: product.id,
          productName: product.name,
          price: product.price,
          quantity: item.quantity,
        ),
      );
    }
    return result;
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
