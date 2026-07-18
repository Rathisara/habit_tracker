import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/servies/supabase_service.dart';
import '../models/auth_user_model.dart';

class AuthRepository {
  AuthRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabaseClient => _client ?? SupabaseService.client;

  Future<AuthUserModel?> signUp({required String email, required String password}) async {
    final response = await _supabaseClient.auth.signUp(email: email, password: password);
    final user = response.user ?? _supabaseClient.auth.currentUser;
    if (user == null) {
      return null;
    }
    return AuthUserModel.fromSupabaseUser(user);
  }

  Future<AuthUserModel?> signIn({required String email, required String password}) async {
    final response = await _supabaseClient.auth.signInWithPassword(email: email, password: password);
    final user = response.user ?? _supabaseClient.auth.currentUser;
    if (user == null) {
      return null;
    }
    return AuthUserModel.fromSupabaseUser(user);
  }

  Future<void> logout() async {
    await _supabaseClient.auth.signOut();
  }

  Future<AuthUserModel?> getCurrentUser() async {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      return null;
    }
    return AuthUserModel.fromSupabaseUser(user);
  }
}