import 'package:flutter/material.dart';

class CategoryConfig {
  static const categories = [
    'Food',
    'Transport',
    'Shopping',
    'Health',
    'Home',
    'Salary',
  ];

  static IconData icon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Health':
        return Icons.health_and_safety;
      case 'Home':
        return Icons.home;
      case 'Salary':
        return Icons.account_balance_wallet;
      default:
        return Icons.category;
    }
  }
}
