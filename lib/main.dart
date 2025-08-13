import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finance_tracker_flutter/screens/auth_screen.dart';
import 'package:finance_tracker_flutter/screens/main_screen.dart';
import 'package:finance_tracker_flutter/theme/theme_notifier.dart';
import 'package:finance_tracker_flutter/theme/app_theme.dart'; // Import the new theme file

// A custom HttpOverrides class to handle SSL handshake errors in development.
// This allows the app to trust self-signed certificates from the backend.
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  HttpOverrides.global = MyHttpOverrides();
  // Wrap the entire application in a ChangeNotifierProvider to manage the theme state.
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: const FinanceTrackerApp(),
    ),
  );
}

class FinanceTrackerApp extends StatelessWidget {
  const FinanceTrackerApp({super.key});

  // This asynchronous method checks SharedPreferences for a stored access token
  // to determine if the user is already logged in.
  Future<bool> _isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('accessToken');
  }

  @override
  Widget build(BuildContext context) {
    // Consumer widget listens for changes in the ThemeNotifier.
    return Consumer<ThemeNotifier>(
      builder: (context, themeNotifier, child) {
        return MaterialApp(
          title: 'Finance Tracker',
          themeMode: themeNotifier.themeMode,
          theme: AppTheme.lightTheme, // Use the new light theme from app_theme.dart
          darkTheme: AppTheme.darkTheme, // Use the new dark theme from app_theme.dart
          debugShowCheckedModeBanner: false,
          // FutureBuilder determines the initial screen based on the login state.
          home: FutureBuilder<bool>(
            future: _isUserLoggedIn(),
            builder: (context, snapshot) {
              // Show a loading indicator while checking for the token.
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              // If the snapshot has data and the user is logged in, show the main app.
              if (snapshot.hasData && snapshot.data == true) {
                return const MainScreen();
              }
              // Otherwise, direct the user to the authentication screen.
              return const AuthScreen();
            },
          ),
        );
      },
    );
  }
}
