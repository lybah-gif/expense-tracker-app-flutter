import 'package:flutter/material.dart';
import '../../models/goal_model.dart';
import '../../services/goal_service.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final goalService = GoalService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Savings Goals"),
        actions: [
          IconButton(
            onPressed: () => _showGoalDialog(context, goalService),
            icon: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<List<Goal>>(
        stream: goalService.getGoals(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState(context, goalService);
          }

          final goals = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: goals.length,
            itemBuilder: (context, index) {
              final goal = goals[index];
              final progress = goal.targetAmount > 0 
                  ? (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0) 
                  : 0.0;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            goal.title, 
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Colors.green, size: 22),
                              tooltip: "Add Savings",
                              onPressed: () => _showAddSavingsDialog(context, goalService, goal),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                              onPressed: () => goalService.deleteGoal(goal.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey.shade100,
                        color: Colors.green,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${AppStrings.currencySymbol} ${goal.currentAmount.toStringAsFixed(0)} saved",
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          "Goal: ${AppStrings.currencySymbol} ${goal.targetAmount.toStringAsFixed(0)}",
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${(progress * 100).toStringAsFixed(0)}% completed",
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, GoalService service) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flag_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("No savings goals yet", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _showGoalDialog(context, service),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Create Your First Goal"),
          ),
        ],
      ),
    );
  }

  void _showGoalDialog(BuildContext context, GoalService service) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Add New Goal"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Goal Title (e.g., Vacation)",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              decoration: InputDecoration(
                labelText: "Target Amount",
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
              if (titleController.text.isNotEmpty && amount != null) {
                service.addGoal(Goal(
                  id: '',
                  title: titleController.text,
                  targetAmount: amount,
                ));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showAddSavingsDialog(BuildContext context, GoalService service, Goal goal) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Add Savings to ${goal.title}"),
        content: TextField(
          controller: amountController,
          decoration: InputDecoration(
            labelText: "Amount to Add",
            prefixText: "${AppStrings.currencySymbol} ",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final addedAmount = double.tryParse(amountController.text);
              if (addedAmount != null && addedAmount > 0) {
                final updatedGoal = Goal(
                  id: goal.id,
                  title: goal.title,
                  targetAmount: goal.targetAmount,
                  currentAmount: goal.currentAmount + addedAmount,
                  deadline: goal.deadline,
                );
                service.updateGoal(updatedGoal);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
