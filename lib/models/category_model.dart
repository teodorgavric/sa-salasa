import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
  });

  // Ikonica se u bazi ne čuva, već se bira po id-ju kategorije
  // (konstantne ikonice su potrebne zbog smanjivanja fonta pri buildu).
  static const Map<String, IconData> _iconsById = {
    'med': Icons.hive,
    'mlecni': Icons.local_drink,
    'povrce': Icons.eco,
    'voce': Icons.apple,
    'meso': Icons.kebab_dining,
    'jaja': Icons.egg,
    'ostalo': Icons.shopping_basket,
  };

  static IconData iconFor(String categoryId) =>
      _iconsById[categoryId] ?? Icons.category;

  CategoryModel copyWith({String? id, String? name, IconData? icon}) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    final id = map['id'] as String;
    return CategoryModel(
      id: id,
      name: map['name'] as String? ?? '',
      icon: iconFor(id),
    );
  }
}
