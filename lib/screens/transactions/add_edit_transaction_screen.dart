import 'package:flutter/material.dart';
import '../../models/expense_model.dart';
import '../../services/expense_service.dart';
import '../../utils/category_config.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/primary_button.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final Expense? expense;
  final bool isIncome;

  const AddEditTransactionScreen({
    super.key,
    this.expense,
    this.isIncome = false, 
  });

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late String _selectedCategory;
  late DateTime _selectedDate;
  late bool _isIncome;
  bool _isLoading = false;

  final ExpenseService _service = ExpenseService();
  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    _isIncome = _isEditing ? widget.expense!.amount > 0 : widget.isIncome;

    _titleController = TextEditingController(text: widget.expense?.title ?? '');
    _amountController = TextEditingController(
      text: widget.expense != null ? widget.expense!.amount.abs().toString() : '',
    );
    _selectedCategory = widget.expense?.category ?? (_isIncome ? 'Salary' : 'Food');
    _selectedDate = widget.expense?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _deleteTransaction() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Transaction"),
        content: const Text("Are you sure you want to delete this transaction? This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isLoading = true);
      try {
        await _service.deleteExpense(widget.expense!.id);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveTransaction() async {
    final title = _titleController.text.trim();
    final amountStr = _amountController.text.trim();

    if (title.isEmpty || amountStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final amount = double.tryParse(amountStr);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid positive amount')));
      return;
    }

    setState(() => _isLoading = true);

    final finalAmount = _isIncome ? amount : -amount;

    try {
      final expense = Expense(
        id: widget.expense?.id ?? '',
        title: title,
        amount: finalAmount,
        category: _selectedCategory,
        date: _selectedDate,
      );

      if (_isEditing) {
        await _service.updateExpense(expense);
      } else {
        await _service.addExpense(expense);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.secondary,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : (_isIncome ? 'Add Income' : 'Add Expense')),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _isLoading ? null : _deleteTransaction,
              tooltip: "Delete Transaction",
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(_titleController, 'Title (e.g., Grocery, Rent)', Icons.edit_note),
              const SizedBox(height: 16),
              _buildTextField(
                _amountController, 
                'Amount', 
                Icons.account_balance_wallet_outlined,
                isNumber: true,
              ),
              const SizedBox(height: 24),
              const Text("Category", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CategoryConfig.categories.map((cat) {
                  return CategoryChip(
                    label: cat,
                    selected: _selectedCategory == cat,
                    onTap: () => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 48),
              if (_isLoading)
                const Center(child: CircularProgressIndicator(color: AppTheme.primary))
              else
                PrimaryButton(
                  text: 'Save Transaction', 
                  onTap: _saveTransaction,
                  color: _isIncome ? Colors.green : AppTheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 20),
        prefixText: isNumber ? "${AppStrings.currencySymbol} " : null,
        prefixStyle: isNumber ? TextStyle(color: _isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold) : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
      ),
    );
  }
}
