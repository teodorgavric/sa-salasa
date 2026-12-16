import 'package:flutter/material.dart';
import 'package:sa_salasa/data/sample_data.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/services/id_generator.dart';

class OrderProvider with ChangeNotifier {
  final List<OrderModel> _orders = List.of(SampleData.orders);

  List<OrderModel> get allOrders => _sortedNewestFirst(_orders);

  List<OrderModel> ordersForBuyer(String buyerId) =>
      _sortedNewestFirst(_orders.where((o) => o.buyerId == buyerId));

  List<OrderModel> ordersForSalas(String salasId) =>
      _sortedNewestFirst(_orders.where((o) => o.salasId == salasId));

  OrderModel? findById(String orderId) {
    for (final order in _orders) {
      if (order.id == orderId) return order;
    }
    return null;
  }

  Future<OrderModel> placeOrder({
    required String buyerId,
    required String salasId,
    required List<OrderItem> items,
    required DeliveryType deliveryType,
    String? deliveryAddress,
    String? note,
  }) async {
    final trimmedNote = note?.trim();
    final order = OrderModel(
      id: IdGenerator.next('o'),
      buyerId: buyerId,
      salasId: salasId,
      items: List.unmodifiable(items),
      totalPrice: items.fold(0.0, (sum, item) => sum + item.total),
      deliveryType: deliveryType,
      deliveryAddress: deliveryType == DeliveryType.delivery
          ? deliveryAddress?.trim()
          : null,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      status: OrderStatus.newOrder,
      createdAt: DateTime.now(),
    );
    _orders.add(order);
    notifyListeners();
    return order;
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(status: status);
    notifyListeners();
  }

  List<OrderModel> _sortedNewestFirst(Iterable<OrderModel> orders) =>
      orders.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
