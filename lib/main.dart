import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finance_tracker_flutter/screens/auth_screen.dart';
import 'package:finance_tracker_flutter/screens/dashboard_screen.dart';
import 'package:finance_tracker_flutter/screens/transactions_screen.dart';
import 'package:finance_tracker_flutter/screens/profile_screen.dart';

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
  // Apply the custom HttpOverrides globally.
  HttpOverrides.global = MyHttpOverrides();
  runApp(const FinanceTrackerApp());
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
    return MaterialApp(
      title: 'Finance Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)))),
      ),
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
            return const MainNavigation();
          }
          // Otherwise, direct the user to the authentication screen.
          return const AuthScreen();
        },
      ),
    );
  }
}

// MainNavigation is the root widget for the main application interface,
// containing the BottomNavigationBar.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // List of the main screens accessible from the bottom navigation bar.
  static final List<Widget> _screens = <Widget>[
    const DashboardScreen(),
    const TransactionsScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps the state of the screens when switching between them.
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Transactions'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
