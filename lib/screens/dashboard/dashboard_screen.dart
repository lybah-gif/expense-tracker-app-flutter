import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../../widgets/expense_tile.dart';
import '../transactions/add_edit_transaction_screen.dart';
import '../profile/profile_screen.dart';
import '../../utils/category_config.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final UserService _userService = UserService();
  AppUser? _user;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardViewModel>().load();
      _loadUser();
    });
  }

  Future<void> _loadUser() async {
    final user = await _userService.getUserData();
    if (mounted) setState(() => _user = user);
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: context.read<DashboardViewModel>().selectedMonth,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      helpText: 'SELECT MONTH',
    );
    if (picked != null && mounted) {
      context.read<DashboardViewModel>().setMonth(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<DashboardViewModel>(
          builder: (context, vm, child) {
            final balance = vm.income - vm.expense;

            return RefreshIndicator(
              onRefresh: () => vm.load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 24),
                    _buildDateHeader(context, vm),
                    const SizedBox(height: 24),
                    _buildSummaryGrid(vm, balance),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        const Text(
                          "Spending Analysis",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down, size: 20, color: AppTheme.textSecondary),
                        const Spacer(),
                        if (vm.currentFilter != 'All')
                          TextButton(
                            onPressed: () => vm.setFilter('All'),
                            child: const Text("Clear Filter"),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildDonutChart(vm),
                    const SizedBox(height: 40),
                    const Text(
                      "Transactions this Month",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    _buildTransactionList(vm),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
              child: const CircleAvatar(
                radius: 25,
                backgroundColor: AppTheme.primary,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Hello,", style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                Text(
                  _user?.name.isEmpty ?? true ? "User" : _user!.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        IconButton(
          onPressed: () => context.read<DashboardViewModel>().load(),
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _buildDateHeader(BuildContext context, DashboardViewModel vm) {
    return InkWell(
      onTap: () => _selectMonth(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat('MMMM yyyy').format(vm.selectedMonth),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primary),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today_outlined, color: AppTheme.primary, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid(DashboardViewModel vm, double balance) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.6,
      children: [
        _buildSummaryItem("Balance", balance, const Color(0xFFFFD8A8), Icons.account_balance_wallet, onTap: () => vm.setFilter('All')),
        _buildSummaryItem("Savings", vm.totalSavings, const Color(0xFFD0EBFF), Icons.savings),
        _buildSummaryItem("Income", vm.income, const Color(0xFFB2F2BB), Icons.trending_up, isSelected: vm.currentFilter == 'Income', onTap: () => vm.setFilter('Income')),
        _buildSummaryItem("Expenses", vm.expense, const Color(0xFFFFC9C9), Icons.trending_down, isSelected: vm.currentFilter == 'Expense', onTap: () => vm.setFilter('Expense')),
      ],
    );
  }

  Widget _buildSummaryItem(String title, double amount, Color color, IconData icon, {bool isSelected = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.8) : color,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? Border.all(color: AppTheme.primary, width: 2) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 16, color: AppTheme.textPrimary),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
            Text(
              "${AppStrings.currencySymbol} ${amount.toStringAsFixed(0)}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonutChart(DashboardViewModel vm) {
    if (vm.expense == 0) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(child: Text("No expenses this month")),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: AspectRatio(
        aspectRatio: 1.2,
        child: PieChart(
          PieChartData(
            sectionsSpace: 4,
            centerSpaceRadius: 60,
            sections: _getSections(vm),
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _getSections(DashboardViewModel vm) {
    final colors = [
      const Color(0xFF63E6BE), // Mint
      const Color(0xFFFFD8A8), // Peach
      const Color(0xFFA5D8FF), // Sky Blue
      const Color(0xFFB197FC), // Lavender
      const Color(0xFFFF8787), // Salmon
      const Color(0xFFD8F5A2), // Lime
    ];
    
    Map<String, double> catMap = {};
    for (var e in vm.filteredExpenses) {
      if (e.amount < 0) catMap[e.category] = (catMap[e.category] ?? 0) + e.amount.abs();
    }

    int i = 0;
    return catMap.entries.map((e) {
      final color = colors[i % colors.length];
      i++;
      final percentage = (e.value / vm.expense * 100).toStringAsFixed(0);
      
      return PieChartSectionData(
        color: color,
        value: e.value,
        radius: 40,
        showTitle: false,
        badgeWidget: _Badge(
          icon: CategoryConfig.icon(e.key),
          percentage: "$percentage%",
          borderColor: color,
        ),
        badgePositionPercentageOffset: 1.4,
      );
    }).toList();
  }

  Widget _buildTransactionList(DashboardViewModel vm) {
    if (vm.filteredExpenses.isEmpty) {
      return const Center(child: Text("No transactions this month."));
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vm.filteredExpenses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final expense = vm.filteredExpenses[index];
        return InkWell(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEditTransactionScreen(expense: expense)),
            );
            if (mounted) context.read<DashboardViewModel>().load();
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ExpenseTile(
              title: expense.title,
              amount: expense.amount,
              category: expense.category,
              date: expense.date,
            ),
          ),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.percentage,
    required this.borderColor,
  });
  final IconData icon;
  final String percentage;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: AppTheme.textPrimary),
        const SizedBox(height: 2),
        Text(
          percentage,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
