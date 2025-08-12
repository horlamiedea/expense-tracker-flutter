import 'package:flutter/material.dart';
import 'dart:math' as math;

class ExpandingActionButton extends StatefulWidget {
  final VoidCallback onDashboardTap;
  final VoidCallback onTransactionsTap;
  final VoidCallback onProfileTap;

  const ExpandingActionButton({
    super.key,
    required this.onDashboardTap,
    required this.onTransactionsTap,
    required this.onProfileTap,
  });

  @override
  State<ExpandingActionButton> createState() => _ExpandingActionButtonState();
}

class _ExpandingActionButtonState extends State<ExpandingActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none, // Allow buttons to appear outside the Stack's initial bounds
      children: [
        // This is the transparent overlay to catch taps and close the menu.
        // It's placed first in the Stack to be at the "back".
        if (_isOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: _toggle,
              child: Container(
                color: Colors.black.withOpacity(0.5),
              ),
            ),
          ),
        // The expanding action buttons are built here, rendered on top of the overlay.
        ..._buildExpandingButtons(),
        // The main FloatingActionButton that is always visible.
        // It will scale down when the menu is open, effectively disappearing.
        ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 0.0).animate(
            CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn),
          ),
          child: FloatingActionButton(
            onPressed: _toggle,
            child: const Icon(Icons.menu),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildExpandingButtons() {
    final buttons = <Widget>[];
    final items = [
      {'icon': Icons.dashboard, 'onTap': widget.onDashboardTap},
      {'icon': Icons.list_alt, 'onTap': widget.onTransactionsTap},
      {'icon': Icons.person, 'onTap': widget.onProfileTap},
    ];

    const double arcRadius = 90.0;
    // Angles for the arc layout: 1.25*pi is up-left, 1.75*pi is up-right.
    const double startAngle = math.pi * 1.25;
    const double endAngle = math.pi * 1.75;
    final double angleStep = (endAngle - startAngle) / (items.length - 1);

    for (int i = 0; i < items.length; i++) {
      final double angle = startAngle + (i * angleStep);
      buttons.add(
        // Animate the position of each button along the arc.
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double x = math.cos(angle) * arcRadius * _controller.value;
            final double y = math.sin(angle) * arcRadius * _controller.value;
            return Transform.translate(
              offset: Offset(x, y),
              child: child,
            );
          },
          // Fade the buttons in and out for a smooth appearance.
          child: FadeTransition(
            opacity: _controller,
            child: _buildSmallFab(
              items[i]['icon'] as IconData,
              items[i]['onTap'] as VoidCallback,
            ),
          ),
        ),
      );
    }
    return buttons;
  }

  Widget _buildSmallFab(IconData icon, VoidCallback onTap) {
    return FloatingActionButton(
      heroTag: null, // Set to null to avoid hero tag conflicts during animation.
      mini: true, // Use smaller, icon-only FABs.
      onPressed: () {
        _toggle(); // Close the menu.
        onTap();   // Perform the navigation action.
      },
      child: Icon(icon),
    );
  }
}
