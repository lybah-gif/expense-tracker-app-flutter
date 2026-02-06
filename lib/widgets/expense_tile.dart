import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/category_config.dart';
import '../utils/app_strings.dart';

class ExpenseTile extends StatelessWidget {
  final String title;
  final double amount;
  final String category;
  final DateTime date;

  const ExpenseTile({
    super.key, 
    required this.title, 
    required this.amount,
    required this.category,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = amount > 0;
    
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          shape: BoxShape.circle,
        ),
        child: Icon(
          CategoryConfig.icon(category),
          color: Colors.orange,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        DateFormat('MMM dd, yyyy').format(date),
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing: Text(
        isIncome 
            ? "+${AppStrings.currencySymbol} ${amount.toStringAsFixed(0)}" 
            : "-${AppStrings.currencySymbol} ${amount.abs().toStringAsFixed(0)}",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: isIncome ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
