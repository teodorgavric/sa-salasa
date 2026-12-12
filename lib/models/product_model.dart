class ProductModel {
  final String id;
  final String salasId;
  final String name;
  // Id kategorije iz CategoryModel (npr. 'med').
  final String category;
  final String description;
  final double price;
  final int quantity;
  final String unit;
  final String imageUrl;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.salasId,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
    this.imageUrl = '',
    required this.createdAt,
  });

  bool get isSoldOut => quantity <= 0;

  ProductModel copyWith({
    String? id,
    String? salasId,
    String? name,
    String? category,
    String? description,
    double? price,
    int? quantity,
    String? unit,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      salasId: salasId ?? this.salasId,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'salasId': salasId,
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'imageUrl': imageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      salasId: map['salasId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'ostalo',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      unit: map['unit'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] as int? ?? 0,
      ),
    );
  }
}
