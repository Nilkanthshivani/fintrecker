import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpenseChart extends StatelessWidget {
  final Map<String, double> categoryData;

  const ExpenseChart({super.key, required this.categoryData});

  @override
  Widget build(BuildContext context) {
    if (categoryData.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text("No expense data available"),
      );
    }

    final total = categoryData.values.fold(0.0, (a, b) => a + b);

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: _buildSections(total),
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildSections(double total) {
    final List<Color> colors = [
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.green,
      Colors.red,
    ];

    int i = 0;

    return categoryData.entries.map((entry) {
      final percentage = (entry.value / total) * 100;

      final section = PieChartSectionData(
        color: colors[i % colors.length],
        value: entry.value,
        title: "${percentage.toStringAsFixed(1)}%",
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );

      i++;
      return section;
    }).toList();
  }
}