import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../core/utils/firestore_parsers.dart';

class CategoryModel extends Equatable {
  const CategoryModel({
    required this.categoryId,
    required this.name,
    this.description = '',
    this.icon = 'category',
    this.createdAt,
  });

  final String categoryId;
  final String name;
  final String description;
  final String icon;
  final DateTime? createdAt;

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return CategoryModel(
      categoryId: doc.id,
      name: d['name'] as String? ?? '',
      description: d['description'] as String? ?? '',
      icon: d['icon'] as String? ?? 'category',
      createdAt: parseTimestamp(d['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'icon': icon,
        'createdAt': FieldValue.serverTimestamp(),
      };

  @override
  List<Object?> get props => [categoryId, name, description, icon, createdAt];
}
