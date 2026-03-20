import 'dart:ui';
import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String icon; // Emoji
  final String colorHex;
  final bool isDefault; // To distinguish inbuilt categories
  final List<String> suggestedTypes; // TransactionType enum names

  const CategoryEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    required this.colorHex,
    this.isDefault = false,
    this.suggestedTypes = const ['debit'],
  });

  /// Helper to get Color object from colorHex
  Color get color {
    // Remove any potential prefixes like # or 0x
    String hex = colorHex
        .toUpperCase()
        .replaceAll('#', '')
        .replaceAll('0X', '');

    // If it's a 6-character hex (e.g. FF90A4), add full opacity
    if (hex.length == 6) {
      hex = 'FF$hex';
    }

    try {
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      // Fallback to a default color if parsing fails
      return const Color(0xFF9E9E9E); // Grey
    }
  }

  CategoryEntity copyWith({
    String? id,
    String? userId,
    String? name,
    String? icon,
    String? colorHex,
    bool? isDefault,
    List<String>? suggestedTypes,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      suggestedTypes: suggestedTypes ?? this.suggestedTypes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    icon,
    colorHex,
    isDefault,
    suggestedTypes,
  ];
}
