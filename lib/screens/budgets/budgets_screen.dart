import 'package:flutter/material.dart';
import '../../models/budget_model.dart';
import '../../services/budget_service.dart';
import '../../utils/category_config.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budgetService = BudgetService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Budgets"),
        actions: [
          IconButton(
            onPressed: () => _showBudgetDialog(context, budgetService),
            icon: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<List<Budget>>(
        stream: budgetService.getBudgets(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState(context, budgetService);
          }

          final budgets = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: budgets.length,
            itemBuilder: (context, index) {
              final budget = budgets[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(CategoryConfig.icon(budget.category), color: AppTheme.primary),
                  ),
                  title: Text(budget.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    "Limit: ${AppStrings.currencySymbol} ${budget.amountLimit.toStringAsFixed(0)}",
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                        onPressed: () => _showBudgetDialog(context, budgetService, budget: budget),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () => budgetService.deleteBudget(budget.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, BudgetService service) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("No budgets set yet", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _showBudgetDialog(context, service),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Set First Budget"),
          ),
        ],
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, BudgetService service, {Budget? budget}) {
    String selectedCategory = budget?.category ?? CategoryConfig.categories.first;
    final amountController = TextEditingController(text: budget?.amountLimit.toString() ?? '');
    final isEditing = budget != null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEditing ? "Edit Budget" : "Add Budget"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    onChanged: (val) => setState(() => selectedCategory = val!),
                    items: CategoryConfig.categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                decoration: InputDecoration(
                  labelText: "Amount Limit",
                  prefixText: "${AppStrings.currencySymbol} ",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);
                if (amount != null) {
                  final newBudget = Budget(
                    id: isEditing ? budget.id : '',
                    category: selectedCategory,
                    amountLimit: amount,
                    period: budget?.period ?? 'Monthly',
                  );
                  isEditing ? service.updateBudget(newBudget) : service.addBudget(newBudget);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(isEditing ? "Update" : "Add"),
            ),
          ],
        ),
      ),
    );
  }
}
