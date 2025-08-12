import 'package:flutter/material.dart';
import 'package:finance_tracker_flutter/screens/dashboard_screen.dart';
import 'package:finance_tracker_flutter/screens/transactions_screen.dart';
import 'package:finance_tracker_flutter/screens/profile_screen.dart';
import 'package:finance_tracker_flutter/widgets/common/expanding_action_button.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final PageController _pageController = PageController();
  final List<Widget> _screens = const [
    DashboardScreen(),
    TransactionsScreen(),
    ProfileScreen(),
  ];

  void _navigateToPage(int pageIndex) {
    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        children: _screens,
        // Disable manual swipe gestures
        physics: const NeverScrollableScrollPhysics(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: ExpandingActionButton(
        onDashboardTap: () => _navigateToPage(0),
        onTransactionsTap: () => _navigateToPage(1),
        onProfileTap: () => _navigateToPage(2),
      ),
    );
  }
}