import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/transaction_model.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;
  final int? index;

  const AddTransactionScreen({super.key, this.transaction, this.index});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  String type = "expense";
  String category = "Food";
  List<String> categories = [
    "Food",
    "Travel",
    "Shopping",
    "Entertainment",
    "Bills",
  ];


  final Color primaryIndigo = const Color(0xFF6366F1);
  final Color expenseRed = const Color(0xFFEF4444);
  final Color incomeGreen = const Color(0xFF10B981);

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      amountController.text = widget.transaction!.amount.toString();
      noteController.text = widget.transaction!.note;
      type = widget.transaction!.type;
      category = widget.transaction!.category;
      if (!categories.contains(category)) categories.add(category);
    }
  }

 
  void _showAddCategoryDialog(bool isDark, Color cardColor, Color textColor) {
    final newCategoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "New Category",
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: newCategoryController,
          autofocus: true,
          style: TextStyle(color: textColor),
          decoration: _inputStyle(
            Icons.add_box_outlined,
            isDark,
            hint: "Category Name",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryIndigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              final name = newCategoryController.text.trim();
              if (name.isNotEmpty) {
                setState(() {
                  categories.add(name);
                  category = name; // Auto-select the new one
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void saveTransaction() {
    final amountText = amountController.text.trim();
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) return;

    final transaction = TransactionModel(
      id: widget.transaction?.id ?? const Uuid().v4(),
      amount: amount,
      type: type,
      category: category,
      date: DateTime.now(),
      note: noteController.text.trim(),
    );

    if (widget.index != null) {
      context.read<TransactionBloc>().add(
        UpdateTransactionEvent(widget.index!, transaction),
      );
    } else {
      context.read<TransactionBloc>().add(AddTransactionEvent(transaction));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF8FAFC);
    final Color cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final Color subTextColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: BackButton(color: textColor),
        title: Text(
          widget.index != null ? "Edit Transaction" : "New Entry",
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 💸 1. AMOUNT SECTION
            Text(
              "How much?",
              style: TextStyle(
                color: subTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextField(
              controller: amountController,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : primaryIndigo,
                letterSpacing: -2,
              ),
              decoration: InputDecoration(
                hintText: "0.00",
                prefixText: "\$ ",
                hintStyle: TextStyle(
                  color: isDark ? Colors.white10 : Colors.grey.shade300,
                ),
                border: InputBorder.none,
              ),
            ),

            const SizedBox(height: 30),

            // 💳 2. MAIN CARD
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildTypeTab("expense", "Expense", isDark),
                      const SizedBox(width: 12),
                      _buildTypeTab("income", "Income", isDark),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Divider(thickness: 1, color: Colors.black12),
                  ),

                 
                  _buildLabel("Category", subTextColor),
                  DropdownButtonFormField<String>(
                    value: category,
                    dropdownColor: cardColor,
                    icon: const Icon(
                      Icons.arrow_drop_down_circle_outlined,
                      size: 20,
                    ),
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: _inputStyle(Icons.grid_view_rounded, isDark),
                    items: [
                      ...categories.map(
                        (e) => DropdownMenuItem(value: e, child: Text(e)),
                      ),
                      const DropdownMenuItem(
                        value: "ADD_NEW_CAT",
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_circle,
                              color: Colors.indigo,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Add New Category",
                              style: TextStyle(
                                color: Colors.indigo,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val == "ADD_NEW_CAT") {
                        _showAddCategoryDialog(isDark, cardColor, textColor);
                      } else {
                        setState(() => category = val!);
                      }
                    },
                  ),

                  const SizedBox(height: 20),

          
                  _buildLabel("Note", subTextColor),
                  TextField(
                    controller: noteController,
                    style: TextStyle(color: textColor),
                    decoration: _inputStyle(
                      Icons.edit_note_rounded,
                      isDark,
                      hint: "What was this for?",
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

          
            GestureDetector(
              onTap: () {
                HapticFeedback.heavyImpact();
                saveTransaction();
              },
              child: Container(
                width: double.infinity,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: type == "expense"
                        ? [expenseRed, const Color(0xFFDC2626)]
                        : [incomeGreen, const Color(0xFF059669)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (type == "expense" ? expenseRed : incomeGreen)
                          .withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.index != null ? "UPDATE" : "SAVE TRANSACTION",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }



  Widget _buildTypeTab(String val, String label, bool isDark) {
    bool isSelected = type == val;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() => type = val);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Colors.white : const Color(0xFF1E293B))
                : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? (isDark ? Colors.black : Colors.white)
                    : Colors.grey,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(IconData icon, bool isDark, {String? hint}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: primaryIndigo.withOpacity(0.5), size: 20),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      filled: true,
      fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
