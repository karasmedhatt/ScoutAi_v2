import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import 'auth_state.dart';

/// Auth Cubit using Clean Architecture
///
/// Uses Use Cases instead of direct service calls
/// Follows single responsibility and dependency inversion principles
class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final supabase.SupabaseClient _supabase;

  AuthCubit({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required supabase.SupabaseClient supabase,
  })  : _supabase = supabase,
        super(const AuthInitial()) {
    // Listen to auth state changes
    _supabase.auth.onAuthStateChange.listen(_handleAuthStateChange);

    // Check if user is already logged in
    _checkCurrentUser();
  }

  /// Check current user on app start
  Future<void> _checkCurrentUser() async {
    emit(const AuthLoading());

    final result = await getCurrentUserUseCase();

    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  /// Handle auth state changes from Supabase
  void _handleAuthStateChange(supabase.AuthState authState) async {
    if (authState.session != null) {
      // User is logged in, fetch profile
      final result = await getCurrentUserUseCase();
      result.fold(
        (failure) => emit(const AuthUnauthenticated()),
        (user) => emit(AuthAuthenticated(user)),
      );
    } else {
      // User logged out
      emit(const AuthUnauthenticated());
    }
  }

  /// Login with email and password
  Future<bool> login(String email, String password) async {
    emit(const AuthLoading());

    final result = await loginUseCase(
      LoginParams(email: email, password: password),
    );

    return result.fold(
      (failure) {
        emit(AuthError(failure.message));
        return false;
      },
      (user) {
        emit(AuthAuthenticated(user));
        return true;
      },
    );
  }

  /// Register a new user
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    int? experience,
    double? height,
    double? weight,
    String? position,
    String? club,
    int? jerseyNumber,
    String? country,
    List<String>? certifications,
    String? associationId,
  }) async {
    emit(const AuthLoading());

    final result = await registerUseCase(
      RegisterParams(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
        experience: experience,
        height: height,
        weight: weight,
        position: position,
        club: club,
        jerseyNumber: jerseyNumber,
        country: country,
        certifications: certifications,
        associationId: associationId,
      ),
    );

    return result.fold(
      (failure) {
        emit(AuthError(failure.message));
        return false;
      },
      (user) {
        emit(AuthAuthenticated(user));
        return true;
      },
    );
  }

  /// Logout
  Future<void> logout() async {
    final result = await logoutUseCase();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }

  /// Clear error and return to unauthenticated state
  void clearError() {
    emit(const AuthUnauthenticated());
  }

  /// Get current user from state
  User? get currentUser {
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

    try {
      // Update the profile_image field in Supabase
      await _supabase.from('users').update({
        'profile_image': imageUrl,
      }).eq('id', currentState.user.id);

      // Refresh user data
      final result = await getCurrentUserUseCase();
      result.fold(
        (failure) => null,
        (user) => emit(AuthAuthenticated(user)),
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Update cover image
  Future<bool> updateCoverImage(String imageUrl) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    try {
      // Update the cover_image field in Supabase
      await _supabase.from('users').update({
        'cover_image': imageUrl,
      }).eq('id', currentState.user.id);

      // Refresh user data
      final result = await getCurrentUserUseCase();
      result.fold(
        (failure) => null,
        (user) => emit(AuthAuthenticated(user)),
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Update user data (bio, phone, player fields, etc.)
  Future<bool> updateUserData(Map<String, dynamic> data) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    try {
      // Update the user profile in Supabase
      await _supabase.from('users').update(data).eq('id', currentState.user.id);

      // Refresh user data
      final result = await getCurrentUserUseCase();
      result.fold(
        (failure) => null,
        (user) => emit(AuthAuthenticated(user)),
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
