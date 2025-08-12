// lib/widgets/spinner.dart
import 'package:flutter/material.dart';

class Spinner extends StatelessWidget {
  const Spinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(
        strokeWidth: 3.0,
        color: Colors.white, // Or your primary color
      ),
    );
  }
}