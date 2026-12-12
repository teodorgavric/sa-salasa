enum DeliveryType { pickup, delivery }

enum OrderStatus {
  newOrder,
  accepted,
  ready,
  completed,
  rejected;

  String get label => switch (this) {
    OrderStatus.newOrder => 'Nova',
    OrderStatus.accepted => 'Prihvaćena',
    OrderStatus.ready => 'Spremna',
    OrderStatus.completed => 'Završena',
    OrderStatus.rejected => 'Odbijena',
  };
}

// Stavka porudžbine čuva naziv i cenu u trenutku kupovine,
// da se istorija ne bi menjala kada prodavac izmeni proizvod.
class OrderItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  OrderItem copyWith({
    String? productId,
    String? productName,
    double? price,
    int? quantity,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] as String? ?? '',
      productName: map['productName'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderModel {
  final String id;
  final String buyerId;
  final String salasId;
  final List<OrderItem> items;
  final double totalPrice;
  final DeliveryType deliveryType;
  final String? deliveryAddress;
  final String? note;
  final OrderStatus status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.buyerId,
    required this.salasId,
    required this.items,
    required this.totalPrice,
    required this.deliveryType,
    this.deliveryAddress,
    this.note,
    this.status = OrderStatus.newOrder,
    required this.createdAt,
  });

  OrderModel copyWith({
    String? id,
    String? buyerId,
    String? salasId,
    List<OrderItem>? items,
    double? totalPrice,
    DeliveryType? deliveryType,
    String? deliveryAddress,
    String? note,
    OrderStatus? status,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      buyerId: buyerId ?? this.buyerId,
      salasId: salasId ?? this.salasId,
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
      deliveryType: deliveryType ?? this.deliveryType,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'buyerId': buyerId,
      'salasId': salasId,
      'items': items.map((item) => item.toMap()).toList(),
      'totalPrice': totalPrice,
      'deliveryType': deliveryType.name,
      'deliveryAddress': deliveryAddress,
      'note': note,
      'status': status.name,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'] as List<dynamic>? ?? [];
    return OrderModel(
      id: map['id'] as String,
      buyerId: map['buyerId'] as String? ?? '',
      salasId: map['salasId'] as String? ?? '',
      items: rawItems
          .map((item) => OrderItem.fromMap(Map<String, dynamic>.from(item)))
          .toList(),
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0,
      deliveryType:
          DeliveryType.values.asNameMap()[map['deliveryType']] ??
          DeliveryType.pickup,
      deliveryAddress: map['deliveryAddress'] as String?,
      note: map['note'] as String?,
      status:
          OrderStatus.values.asNameMap()[map['status']] ?? OrderStatus.newOrder,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] as int? ?? 0,
      ),
    );
  }
}
