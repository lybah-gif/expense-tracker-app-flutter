import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../models/expense_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_strings.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _filter = 'This Month';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.secondary,
      appBar: AppBar(title: const Text("Financial Reports")),
      body: Consumer<DashboardViewModel>(
        builder: (context, vm, child) {
          final filteredExpenses = _getFilteredExpenses(vm.allExpenses);

          if (filteredExpenses.isEmpty) {
            return const Center(child: Text("No data for the selected period."));
          }

          final categoryData = _getCategoryData(filteredExpenses);
          final income = _calculateTotal(filteredExpenses, isIncome: true);
          final expense = _calculateTotal(filteredExpenses, isIncome: false);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterChips(),
                const SizedBox(height: 24),
                _buildSpendingCard(context, categoryData, expense),
                const SizedBox(height: 24),
                _buildComparisonCard(context, income, expense),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _filterChip('This Week'),
        const SizedBox(width: 8),
        _filterChip('This Month'),
      ],
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _filter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = label),
      selectedColor: AppTheme.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildSpendingCard(BuildContext context, Map<String, double> categoryData, double totalExpense) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text("Spending by Category", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: _generatePieSections(categoryData, totalExpense),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildLegend(categoryData),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(BuildContext context, double income, double expense) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text("Income vs Expense", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                barGroups: [
                  _buildBarGroup(0, income, Colors.green),
                  _buildBarGroup(1, expense, Colors.red),
                ],
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            value == 0 ? "Income" : "Expense", 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _amountSummary("Income", income, Colors.green),
              _amountSummary("Expense", expense, Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _amountSummary(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        Text(
          "${AppStrings.currencySymbol} ${amount.toStringAsFixed(0)}", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
        ),
      ],
    );
  }

  List<Expense> _getFilteredExpenses(List<Expense> allExpenses) {
    final now = DateTime.now();
    DateTime startDate = _filter == 'This Week' 
        ? now.subtract(Duration(days: now.weekday - 1)) 
        : DateTime(now.year, now.month, 1);
    return allExpenses.where((e) => e.date.isAfter(startDate)).toList();
  }

  Map<String, double> _getCategoryData(List<Expense> expenses) {
    Map<String, double> data = {};
    for (var e in expenses) {
      if (e.amount < 0) data[e.category] = (data[e.category] ?? 0) + e.amount.abs();
    }
    return data;
  }

  double _calculateTotal(List<Expense> expenses, {required bool isIncome}) {
    return expenses.where((e) => isIncome ? e.amount > 0 : e.amount < 0).fold(0.0, (sum, e) => sum + e.amount.abs());
  }

  List<PieChartSectionData> _generatePieSections(Map<String, double> categoryData, double totalExpense) {
    if (totalExpense == 0) return [];
    final colors = [
      const Color(0xFF74C0FC), const Color(0xFF63E6BE), const Color(0xFFFFD8A8), 
      const Color(0xFFB197FC), const Color(0xFFFF8787), const Color(0xFFA5D8FF)
    ];
    int i = 0;
    return categoryData.entries.map((entry) {
      final color = colors[i % colors.length];
      i++;
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${(entry.value / totalExpense * 100).toStringAsFixed(0)}%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  Widget _buildLegend(Map<String, double> categoryData) {
    final colors = [
      const Color(0xFF74C0FC), const Color(0xFF63E6BE), const Color(0xFFFFD8A8), 
      const Color(0xFFB197FC), const Color(0xFFFF8787), const Color(0xFFA5D8FF)
    ];
    int i = 0;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: categoryData.keys.map((cat) {
        final color = colors[i % colors.length];
        i++;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(cat, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ],
        );
      }).toList(),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, Color color) {
    return BarChartGroupData(x: x, barRods: [
      BarChartRodData(
        toY: y, color: color.withOpacity(0.8), width: 25, 
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6))
      )
    ]);
  }
}
