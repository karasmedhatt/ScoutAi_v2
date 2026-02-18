// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:scoutai/main.dart';
import 'package:scoutai/config/supabase_config.dart';
import 'package:scoutai/core/di/dependency_injection.dart';

void main() {
  setUpAll(() async {
    // Initialize Supabase before running tests
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
  });

  testWidgets('App builds without errors', (WidgetTester tester) async {
    // Initialize dependencies for testing
    final di = DependencyInjection();
    di.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(ScoutAIApp(di: di));

    // Just verify the app builds without crashing
    // This is a basic smoke test
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
