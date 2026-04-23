import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  // --- Logic Methods (Kept exactly as per your request) ---
  double getIncome(List transactions) {
    return transactions
        .where((t) => t.type == "income")
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getExpense(List transactions) {
    return transactions
        .where((t) => t.type == "expense")
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Map<String, double> getCategoryData(List transactions) {
    final Map<String, double> data = {};
    for (var t in transactions) {
      if (t.type == "expense") {
        data[t.category] = (data[t.category] ?? 0) + t.amount;
      }
    }
    return data;
  }

  String getTopCategory(Map<String, double> data) {
    if (data.isEmpty) return "No data";
    String topCategory = data.keys.first;
    double max = data[topCategory]!;
    data.forEach((key, value) {
      if (value > max) {
        max = value;
        topCategory = key;
      }
    });
    return "$topCategory (₹ $max)";
  }

  String getInsight(double income, double expense) {
    if (expense > income) return "You are spending more than earning ⚠️";
    if (income > expense) return "Great! You are saving money 💰";
    return "Balanced income and expense ⚖️";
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
    final Color primaryIndigo = const Color(0xFF6366F1);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Financial Insights",
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoaded) {
            final transactions = state.transactions;
            final income = getIncome(transactions);
            final expense = getExpense(transactions);
            final categoryData = getCategoryData(transactions);
            final insightText = getInsight(income, expense);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

        
                  _buildInsightCard(
                    title: "Income vs Expense",
                    content: "Income: ₹ $income\nExpense: ₹ $expense",
                    icon: Icons.compare_arrows,
                    iconColor: primaryIndigo,
                    cardBg: cardColor,
                    text: textColor,
                    subText: subTextColor,
                  ),

                
                  _buildInsightCard(
                    title: "Top Spending Category",
                    content: getTopCategory(categoryData),
                    icon: Icons.trending_up,
                    iconColor: const Color(0xFFEF4444),
                    cardBg: cardColor,
                    text: textColor,
                    subText: subTextColor,
                  ),

                
                  _buildInsightCard(
                    title: "Total Activity",
                    content: "${transactions.length} entries recorded",
                    icon: Icons.history,
                    iconColor: const Color(0xFF10B981),
                    cardBg: cardColor,
                    text: textColor,
                    subText: subTextColor,
                  ),

                  const SizedBox(height: 24),

                
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                            : [const Color(0xFFEEF2FF), Colors.white],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: primaryIndigo.withOpacity(0.1),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: primaryIndigo,
                          size: 30,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          insightText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

 
  Widget _buildInsightCard({
    required String title,
    required String content,
    required IconData icon,
    required Color iconColor,
    required Color cardBg,
    required Color text,
    required Color subText,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: subText,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    color: text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
