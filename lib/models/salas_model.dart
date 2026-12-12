enum SalasStatus { pending, approved, rejected }

class SalasModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String city;
  final String address;
  final String phone;
  final bool offersPickup;
  final bool offersDelivery;
  final double? latitude;
  final double? longitude;
  final SalasStatus status;
  final DateTime createdAt;

  const SalasModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.city,
    required this.address,
    required this.phone,
    required this.offersPickup,
    required this.offersDelivery,
    this.latitude,
    this.longitude,
    this.status = SalasStatus.pending,
    required this.createdAt,
  });

  SalasModel copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? description,
    String? city,
    String? address,
    String? phone,
    bool? offersPickup,
    bool? offersDelivery,
    double? latitude,
    double? longitude,
    SalasStatus? status,
    DateTime? createdAt,
  }) {
    return SalasModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      city: city ?? this.city,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      offersPickup: offersPickup ?? this.offersPickup,
      offersDelivery: offersDelivery ?? this.offersDelivery,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'city': city,
      'address': address,
      'phone': phone,
      'offersPickup': offersPickup,
      'offersDelivery': offersDelivery,
      'latitude': latitude,
      'longitude': longitude,
      'status': status.name,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory SalasModel.fromMap(Map<String, dynamic> map) {
    return SalasModel(
      id: map['id'] as String,
      ownerId: map['ownerId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      city: map['city'] as String? ?? '',
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      offersPickup: map['offersPickup'] as bool? ?? false,
      offersDelivery: map['offersDelivery'] as bool? ?? false,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      status:
          SalasStatus.values.asNameMap()[map['status']] ?? SalasStatus.pending,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] as int? ?? 0,
      ),
    );
  }
}
