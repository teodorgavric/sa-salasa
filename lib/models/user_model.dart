enum UserRole { buyer, seller, admin }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String city;
  final UserRole role;
  // Prodavac je registrovani korisnik koji ima salaš.
  final String? salasId;
  final bool isBlocked;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    required this.role,
    this.salasId,
    this.isBlocked = false,
    required this.createdAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? city,
    UserRole? role,
    String? salasId,
    bool clearSalasId = false,
    bool? isBlocked,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      city: city ?? this.city,
      role: role ?? this.role,
      salasId: clearSalasId ? null : (salasId ?? this.salasId),
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'city': city,
      'role': role.name,
      'salasId': salasId,
      'isBlocked': isBlocked,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      city: map['city'] as String? ?? '',
      role: UserRole.values.asNameMap()[map['role']] ?? UserRole.buyer,
      salasId: map['salasId'] as String?,
      isBlocked: map['isBlocked'] as bool? ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] as int? ?? 0,
      ),
    );
  }
}
