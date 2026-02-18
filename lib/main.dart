import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart';
import 'config/supabase_config.dart';
import 'config/router.dart';
import 'core/di/dependency_injection.dart';
import 'cubits/feed/feed_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  // Initialize dependencies
  final di = DependencyInjection();
  di.init();

  runApp(ScoutAIApp(di: di));
}

class ScoutAIApp extends StatelessWidget {
  final DependencyInjection di;

  const ScoutAIApp({super.key, required this.di});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: di.authCubit),
        BlocProvider(create: (_) => FeedCubit()),
      ],
      child: Builder(
        builder: (context) {
          final appRouter = AppRouter(di.authCubit);

          return MaterialApp.router(
            title: 'ScoutAI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            routerConfig: appRouter.router,
          );
        },
      ),
    );
  }
}
