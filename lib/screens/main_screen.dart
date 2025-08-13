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
  
  // This function will be passed to the DashboardScreen.
  void _navigateToPage(int pageIndex) {
    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- CORRECTION IS HERE ---
    // The list of screens is now defined inside the build method
    // so it can access the _navigateToPage function.
    final List<Widget> screens = [
      DashboardScreen(onViewAll: () => _navigateToPage(1)), // Correctly pass the callback
      const TransactionsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        children: screens, // Use the correctly initialized list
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
