import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUserModel {
  const AuthUserModel({
    required this.id,
    this.email,
    this.name,
    this.createdAt,
  });

  final String id;
  final String? email;
  final String? name;
  final DateTime? createdAt;

  AuthUserModel copyWith({String? id, String? email, String? name, DateTime? createdAt}) {
    return AuthUserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      name: json['name'] as String?,
      createdAt: json['created_at'] == null ? null : DateTime.tryParse(json['created_at'].toString()),
    );
  }

  factory AuthUserModel.fromSupabaseUser(User user) {
    return AuthUserModel(
      id: user.id,
      email: user.email,
      name: user.userMetadata?['full_name']?.toString() ?? user.userMetadata?['name']?.toString(),
      createdAt: DateTime.tryParse(user.createdAt.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}