import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';

/// Dependency Injection Container
///
/// This class manages the creation and lifecycle of dependencies
/// following the Clean Architecture principles
class DependencyInjection {
  static final DependencyInjection _instance = DependencyInjection._internal();

  factory DependencyInjection() => _instance;

  DependencyInjection._internal();

  // Supabase client
  late final SupabaseClient supabaseClient;

  // Data Sources
  late final AuthRemoteDataSource authRemoteDataSource;

  // Repositories
  late final AuthRepository authRepository;

  // Use Cases
  late final LoginUseCase loginUseCase;
  late final RegisterUseCase registerUseCase;
  late final LogoutUseCase logoutUseCase;
  late final GetCurrentUserUseCase getCurrentUserUseCase;

  // Cubits
  late final AuthCubit authCubit;

  /// Initialize all dependencies
  void init() {
    // Supabase client
    supabaseClient = Supabase.instance.client;

    // Data Sources
    authRemoteDataSource = AuthRemoteDataSourceImpl(
      supabase: supabaseClient,
    );

    // Repositories
    authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
    );

    // Use Cases
    loginUseCase = LoginUseCase(authRepository);
    registerUseCase = RegisterUseCase(authRepository);
    logoutUseCase = LogoutUseCase(authRepository);
    getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);

    // Cubits
    authCubit = AuthCubit(
      loginUseCase: loginUseCase,
      registerUseCase: registerUseCase,
      logoutUseCase: logoutUseCase,
      getCurrentUserUseCase: getCurrentUserUseCase,
      supabase: supabaseClient,
    );
  }

  /// Dispose resources
  void dispose() {
    authCubit.close();
  }
}
