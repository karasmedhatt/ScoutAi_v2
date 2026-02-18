import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scoutai/features/auth/domain/entities/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../models/user_model.dart';
import '../../services/supabase_auth_service.dart';
import '../../services/user_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final SupabaseAuthService _authService = SupabaseAuthService();
  final UserService _userService = UserService();

  AuthCubit() : super(const AuthInitial()) {
    // Listen to auth state changes
    _authService.authStateChanges.listen((supabase.AuthState authState) {
      _handleAuthStateChange(authState);
    });

    // Check if user is already logged in
    _checkCurrentUser();
  }

  /// Check current user on app start
  Future<void> _checkCurrentUser() async {
    emit(const AuthLoading());
    final user = _authService.currentUser;
    if (user != null) {
      final userProfile = await _userService.getUserProfile(user.id);
      if (userProfile != null) {
        emit(AuthAuthenticated(userProfile));
      } else {
        emit(const AuthUnauthenticated());
      }
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  /// Handle auth state changes from Supabase
  Future<void> _handleAuthStateChange(supabase.AuthState authState) async {
    print('🔔 Auth state changed: ${authState.event}');

    // Only handle SIGNED_IN and SIGNED_OUT events
    if (authState.event == supabase.AuthChangeEvent.signedIn) {
      final user = authState.session?.user;
      if (user != null) {
        print('✅ User signed in: ${user.email}');
        final userProfile = await _userService.getUserProfile(user.id);
        if (userProfile != null) {
          emit(AuthAuthenticated(userProfile));
        } else {
          print('❌ Failed to load user profile');
          emit(const AuthUnauthenticated());
        }
      }
    } else if (authState.event == supabase.AuthChangeEvent.signedOut) {
      print('👋 User signed out');
      emit(const AuthUnauthenticated());
    }
    // Ignore other events like TOKEN_REFRESHED to prevent unnecessary state changes
  }

  /// Login with email and password
  Future<bool> login(String email, String password) async {
    emit(const AuthLoading());

    final result = await _authService.signIn(
      email: email,
      password: password,
    );

    if (result['success'] == true) {
      final user = result['user'] as supabase.User;
      final userProfile = await _userService.getUserProfile(user.id);
      if (userProfile != null) {
        emit(AuthAuthenticated(userProfile));
        return true;
      } else {
        emit(const AuthError('Failed to load user profile'));
        return false;
      }
    } else {
      final error = result['error'] as String? ?? 'Login failed';
      emit(AuthError(error));
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    int? experience,
    // Player fields
    double? height,
    double? weight,
    String? position,
    String? club,
    int? jerseyNumber,
    String? country,
    // Coach/Scout fields
    List<String>? certifications,
    String? associationId,
  }) async {
    emit(const AuthLoading());

    try {
      final result = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        role: role,
        experience: experience,
        phone: phone,
        height: height,
        weight: weight,
        position: position,
        club: club,
        jerseyNumber: jerseyNumber,
        country: country,
        certifications: certifications,
        associationId: associationId,
      );

      if (result['success'] == true) {
        final userData = result['userData'] as UserModel?;

        if (userData != null) {
          emit(AuthAuthenticated(userData));
        } else {
          final user = result['user'] as supabase.User;
          final profile = await _authService.getUserProfile(user.id);

          if (profile != null) {
            emit(AuthAuthenticated(profile));
          } else {
            emit(const AuthError('Account created but profile loading failed'));
            return false;
          }
        }

        return true;
      } else {
        emit(AuthError(
            result['error'] ?? 'Registration failed')); // ✅ positional
        return false;
      }
    } catch (e) {
      emit(AuthError(e.toString())); // ✅ positional
      return false;
    }
  }

  /// Login with Google
  Future<bool> loginWithGoogle() async {
    emit(const AuthLoading());

    final result = await _authService.signInWithGoogle();

    if (result['success'] == true) {
      // User will be updated via auth state listener
      return true;
    } else {
      final error = result['error'] as String? ?? 'Google login failed';
      emit(AuthError(error));
      return false;
    }
  }

  /// Login with Apple
  Future<bool> loginWithApple() async {
    emit(const AuthLoading());

    final result = await _authService.signInWithApple();

    if (result['success'] == true) {
      // User will be updated via auth state listener
      return true;
    } else {
      final error = result['error'] as String? ?? 'Apple login failed';
      emit(AuthError(error));
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _authService.signOut();
    emit(const AuthUnauthenticated());
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    emit(const AuthLoading());

    final result = await _authService.resetPassword(email);

    if (result['success'] == true) {
      emit(const AuthUnauthenticated());
      return true;
    } else {
      final error = result['error'] as String? ?? 'Password reset failed';
      emit(AuthError(error));
      return false;
    }
  }

  /// Clear error and return to unauthenticated state
  void clearError() {
    emit(const AuthUnauthenticated());
  }

  /// Update user profile
  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    final success = await _userService.updateUserProfile(
      currentState.user.id,
      updates,
    );

    if (success) {
      // Refresh user data
      final updatedUser =
          await _userService.getUserProfile(currentState.user.id);
      if (updatedUser != null) {
        emit(AuthAuthenticated(updatedUser));
      }
    }

    return success;
  }

  /// Get current user from state
  UserModel? get currentUser {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      return currentState.user;
    }
    return null;
  }

  /// Check if user is authenticated
  bool get isAuthenticated => state is AuthAuthenticated;

  /// Update profile image
  Future<bool> updateProfileImage(String imageUrl) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    final success = await _userService.updateUserProfile(
      currentState.user.id,
      {'profile_image': imageUrl},
    );

    if (success) {
      final updatedUser =
          await _userService.getUserProfile(currentState.user.id);
      if (updatedUser != null) {
        emit(AuthAuthenticated(updatedUser));
      }
    }

    return success;
  }

  /// Update cover image
  Future<bool> updateCoverImage(String imageUrl) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    final success = await _userService.updateUserProfile(
      currentState.user.id,
      {'cover_image': imageUrl},
    );

    if (success) {
      final updatedUser =
          await _userService.getUserProfile(currentState.user.id);
      if (updatedUser != null) {
        emit(AuthAuthenticated(updatedUser));
      }
    }

    return success;
  }

  /// Update user data (bio, phone, etc.)
  Future<bool> updateUserData(Map<String, dynamic> data) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    // Don't emit AuthLoading to prevent navigation issues

    final success = await _userService.updateUserProfile(
      currentState.user.id,
      data,
    );

    if (success) {
      final updatedUser =
          await _userService.getUserProfile(currentState.user.id);
      if (updatedUser != null) {
        emit(AuthAuthenticated(updatedUser));
        return true;
      }
    }

    emit(AuthAuthenticated(currentState.user));
    return false;
  }
}
