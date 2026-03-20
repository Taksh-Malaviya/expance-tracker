import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.userId,
    required super.name,
    required super.icon,
    required super.colorHex,
    super.isDefault,
    super.suggestedTypes,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      colorHex: json['colorHex'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
      suggestedTypes:
          (json['suggestedTypes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['debit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'icon': icon,
      'colorHex': colorHex,
      'isDefault': isDefault,
      'suggestedTypes': suggestedTypes,
    };
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      icon: entity.icon,
      colorHex: entity.colorHex,
      isDefault: entity.isDefault,
      suggestedTypes: entity.suggestedTypes,
    );
  }
}
