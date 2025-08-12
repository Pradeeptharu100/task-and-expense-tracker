import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_and_expense_tracker/core/supabase/supabase.dart';
import 'package:task_and_expense_tracker/core/themes/them.dart';
import 'package:task_and_expense_tracker/features/bottom_nav_bar/screens/bottom_nav_bar_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    anonKey: SupabaseConfig.anonKey,
    url: SupabaseConfig.supabaseUrl,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flow & Flourish',
      debugShowCheckedModeBanner: false,
      theme: darkTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: StreamBuilder<AuthState>(
        stream: SupabaseAuth.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final isAuthenticated =
              snapshot.hasData &&
              snapshot.data!.event != AuthChangeEvent.signedOut &&
              snapshot.data!.session != null;

          return const HomePage();
        },
      ),
    );
  }
}
