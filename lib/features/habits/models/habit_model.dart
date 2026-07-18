import 'package:flutter/material.dart';

class HabitModel {
  const HabitModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.icon,
    this.color,
    this.reminderTime,
    this.isArchived = false,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? icon;
  final String? color;
  final String? reminderTime;
  final bool isArchived;
  final DateTime? createdAt;

  HabitModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? icon,
    String? color,
    String? reminderTime,
    bool? isArchived,
    DateTime? createdAt,
  }) {
    return HabitModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      reminderTime: reminderTime ?? this.reminderTime,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory HabitModel.fromJson(Map<String, dynamic> json) {
    return HabitModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      reminderTime: json['reminder_time'] as String?,
      isArchived: json['is_archived'] as bool? ?? false,
      createdAt: json['created_at'] == null ? null : DateTime.tryParse(json['created_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'icon': icon,
      'color': color,
      'reminder_time': reminderTime,
      'is_archived': isArchived,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  static Color parseColor(String? value, {Color fallback = const Color(0xFF256A68)}) {
    if (value == null || value.isEmpty) {
      return fallback;
    }

    final normalized = value.replaceAll('#', '');
    if (normalized.length == 6) {
      return Color(int.parse('FF$normalized', radix: 16));
    }

    if (normalized.length == 8) {
      return Color(int.parse(normalized, radix: 16));
    }

    return fallback;
  }

  static String colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  static IconData iconFromName(String? value) {
    switch (value) {
      case 'brain':
        return Icons.psychology_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'dumbbell':
        return Icons.fitness_center_rounded;
      case 'heart':
        return Icons.favorite_rounded;
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'moon':
        return Icons.nightlight_round;
      case 'coffee':
        return Icons.coffee_rounded;
      case 'sparkles':
        return Icons.auto_awesome_rounded;
      case 'flame':
        return Icons.local_fire_department_rounded;
      case 'leaf':
        return Icons.eco_rounded;
      case 'camera':
        return Icons.photo_camera_rounded;
      case 'layers':
        return Icons.layers_rounded;
      default:
        return Icons.circle_outlined;
    }
  }
}