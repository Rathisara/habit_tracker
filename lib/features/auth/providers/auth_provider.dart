import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auth_user_model.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository}) : _repository = repository ?? AuthRepository() {
    try {
      _subscription = Supabase.instance.client.auth.onAuthStateChange.listen((event) {
        final user = event.session?.user;
        _currentUser = user == null ? null : AuthUserModel.fromSupabaseUser(user);
        _isInitializing = false;
        notifyListeners();
      });
    } catch (_) {
      _subscription = null;
      _isInitializing = false;
      scheduleMicrotask(notifyListeners);
      return;
    }
    _loadCurrentUser();
  }

  final AuthRepository _repository;
  StreamSubscription<AuthState>? _subscription;

  bool _isLoading = false;
  bool _isInitializing = true;
  AuthUserModel? _currentUser;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  AuthUserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<void> _loadCurrentUser() async {
    try {
      _currentUser = await _repository.getCurrentUser();
    } catch (error) {
      _errorMessage = _friendlyError(error);
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final user = await _repository.signUp(email: email, password: password);
      _currentUser = user ?? await _repository.getCurrentUser();
      return _currentUser != null;
    } catch (error) {
      _errorMessage = _friendlyError(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final user = await _repository.signIn(email: email, password: password);
      _currentUser = user ?? await _repository.getCurrentUser();
      return _currentUser != null;
    } catch (error) {
      _errorMessage = _friendlyError(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _repository.logout();
      _currentUser = null;
    } catch (error) {
      _errorMessage = _friendlyError(error);
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _friendlyError(Object error) {
    if (error is AuthException) {
      return error.message;
    }
    return error.toString();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}