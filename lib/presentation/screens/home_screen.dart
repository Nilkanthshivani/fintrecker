import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../widgets/expense_chart.dart'; 
import 'add_transaction_screen.dart';
import 'insights_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const HomeScreen({super.key, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";
  final double goalAmount = 10000;


  List filteredTransactions(List transactions) {
    if (searchQuery.isEmpty) return transactions;
    return transactions.where((t) {
      return t.category.toLowerCase().contains(searchQuery.toLowerCase()) ||
          t.note.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  double getIncome(List transactions) => transactions
      .where((t) => t.type == "income")
      .fold(0, (sum, t) => sum + t.amount);

  double getExpense(List transactions) => transactions
      .where((t) => t.type == "expense")
      .fold(0, (sum, t) => sum + t.amount);

  double getBalance(List transactions) =>
      getIncome(transactions) - getExpense(transactions);

  double getProgress(double savings) =>
      goalAmount == 0 ? 0 : (savings / goalAmount).clamp(0, 1);

  Map<String, double> getCategoryData(List transactions) {
    final Map<String, double> data = {};
    for (var t in transactions) {
      if (t.type == "expense") {
        data[t.category] = (data[t.category] ?? 0) + t.amount;
      }
    }
    return data;
  }


  void _confirmDelete(BuildContext context, int index, dynamic transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Delete Transaction?"),
        content: Text("Remove '${transaction.category}' from your records?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionBloc>().add(
                DeleteTransactionEvent(index),
              );
              Navigator.pop(context);

              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Transaction deleted"),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              "Delete",
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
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
    const Color primaryIndigo = Color(0xFF6366F1);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Finance Dashboard",
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.brightness_6, color: textColor),
            onPressed: widget.toggleTheme,
          ),
          IconButton(
            icon: Icon(Icons.insights, color: textColor),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InsightsScreen()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoaded) {
            final allTransactions = state.transactions;
            final transactions = filteredTransactions(allTransactions);
            final income = getIncome(allTransactions);
            final expense = getExpense(allTransactions);
            final balance = getBalance(allTransactions);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                children: [
                  _buildSearchBar(
                    cardColor,
                    textColor,
                    subTextColor,
                    primaryIndigo,
                  ),
                  _buildBalanceCard(balance, primaryIndigo),
                  _buildStatsRow(income, expense, cardColor),

                  // --- PIE CHART SECTION ---
                  if (allTransactions.any((t) => t.type == "expense"))
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ExpenseChart(
                        categoryData: getCategoryData(allTransactions),
                      ),
                    ),

                  _buildSavingsSection(
                    balance,
                    textColor,
                    cardColor,
                    primaryIndigo,
                    isDark,
                  ),
                  _buildSectionHeader("Recent Transactions", textColor),

                  transactions.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(40),
                          child: Text(
                            "No transactions found",
                            style: TextStyle(color: subTextColor),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: transactions.length,
                          itemBuilder: (context, index) {
                            return _buildTransactionItem(
                              transactions[index],
                              index,
                              cardColor,
                              textColor,
                              subTextColor,
                            );
                          },
                        ),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryIndigo,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
      ),
    );
  }

  

  Widget _buildSearchBar(
    Color cardColor,
    Color textColor,
    Color subTextColor,
    Color primary,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        style: TextStyle(color: textColor),
        onChanged: (value) => setState(() => searchQuery = value.trim()),
        decoration: InputDecoration(
          hintText: "Search categories or notes...",
          prefixIcon: Icon(Icons.search, color: primary),
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(double balance, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, const Color(0xFF4338CA)]),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          const Text(
            "Total Balance",
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "₹ $balance",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(double inc, double exp, Color cardColor) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildSmallStat("Income", inc, const Color(0xFF10B981), cardColor),
          const SizedBox(width: 12),
          _buildSmallStat("Expense", exp, const Color(0xFFEF4444), cardColor),
        ],
      ),
    );
  }

  Widget _buildSmallStat(String label, double val, Color accent, Color cardBg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            Text(
              "₹ $val",
              style: TextStyle(
                color: accent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(
    dynamic t,
    int index,
    Color cardBg,
    Color text,
    Color subText,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (t.type == "income" ? Colors.green : Colors.red)
              .withOpacity(0.1),
          child: Icon(
            t.type == "income" ? Icons.south_west : Icons.north_east,
            color: t.type == "income" ? Colors.green : Colors.red,
            size: 16,
          ),
        ),
        title: Text(
          t.category,
          style: TextStyle(color: text, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(t.note, style: TextStyle(color: subText, fontSize: 11)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${t.type == "income" ? "+" : "-"} ₹${t.amount}",
              style: TextStyle(
                color: t.type == "income" ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: Color(0xFFEF4444),
              ),
              onPressed: () => _confirmDelete(context, index, t),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildSavingsSection(
    double balance,
    Color text,
    Color cardBg,
    Color primary,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Savings Goal: ₹ $goalAmount",
                style: TextStyle(color: text, fontWeight: FontWeight.bold),
              ),
              Text(
                "${(getProgress(balance) * 100).toStringAsFixed(0)}%",
                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: getProgress(balance),
            backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200,
            color: primary,
            minHeight: 8,
          ),
        ],
      ),
    );
  }
}
