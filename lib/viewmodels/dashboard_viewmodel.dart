import 'package:flutter/material.dart';
import '../services/expense_service.dart';
import '../services/goal_service.dart';
import '../models/expense_model.dart';
import '../models/goal_model.dart';

class DashboardViewModel extends ChangeNotifier {
  final _expenseService = ExpenseService();
  final _goalService = GoalService();

  List<Expense> allExpenses = [];
  List<Expense> filteredExpenses = [];
  List<Goal> allGoals = [];
  
  double income = 0;
  double expense = 0;
  double totalSavings = 0;
  String currentFilter = 'All';
  
  DateTime selectedMonth = DateTime.now();

  Future<void> load() async {
    allExpenses = await _expenseService.fetchExpenses();
    
    // Load goals
    final goalsList = await _goalService.getGoals().first;
    allGoals = goalsList;
    totalSavings = goalsList.fold(0, (sum, item) => sum + item.currentAmount);
    
    updateDisplayData();
  }

  void updateDisplayData() {
    _applyMonthFilter();
    _calculateSummaries();
    _applyTypeFilter();
    notifyListeners();
  }

  void setMonth(DateTime date) {
    selectedMonth = date;
    updateDisplayData();
  }

  void _applyMonthFilter() {
    filteredExpenses = allExpenses.where((e) {
      return e.date.month == selectedMonth.month && e.date.year == selectedMonth.year;
    }).toList();
  }

  void _calculateSummaries() {
    income = 0;
    expense = 0;
    for (var e in filteredExpenses) {
      if (e.amount > 0) {
        income += e.amount;
      } else {
        expense += e.amount.abs();
      }
    }
  }

  void setFilter(String filter) {
    currentFilter = (currentFilter == filter) ? 'All' : filter;
    _applyTypeFilter();
    notifyListeners();
  }

  void _applyTypeFilter() {
    if (currentFilter == 'Income') {
      filteredExpenses = filteredExpenses.where((e) => e.amount > 0).toList();
    } else if (currentFilter == 'Expense') {
      filteredExpenses = filteredExpenses.where((e) => e.amount < 0).toList();
    }
    // If 'All', we keep the monthly filtered list as is
  }
}
