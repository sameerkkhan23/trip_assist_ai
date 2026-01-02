import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';
import 'package:trip_assist_ai/screens/dashboard_screen.dart';
import 'package:trip_assist_ai/screens/login_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider()..tryAutoLogin(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trip Assist AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00796B)),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00796B),
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF00796B),
        ),
      ),
      home: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.isAuthenticated) {
            return const DashboardScreen();
          } 
          return const LoginScreen();
        },
      ),
    );
  }
}
