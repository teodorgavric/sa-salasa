class CartItemModel {
  final String id;
  final String productId;
  final int quantity;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.quantity,
  });

  CartItemModel copyWith({String? id, String? productId, int? quantity}) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'productId': productId, 'quantity': quantity};
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'] as String,
      productId: map['productId'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
