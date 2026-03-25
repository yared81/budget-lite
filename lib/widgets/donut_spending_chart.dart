import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DonutSpendingChart extends StatelessWidget {
  final List<Map<String, dynamic>> data; // [{category:..., amount:...}]
  final int? selectedIndex;
  final void Function(int idx)? onTap;

  const DonutSpendingChart({super.key, required this.data, this.selectedIndex, this.onTap});

  double get total => data.fold(0.0, (p, e) => p + (e['amount'] as double));

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No expenses to display')),
      );
    }
    return SizedBox(
      height: 200,
      width: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 64,
              startDegreeOffset: -90,
              sections: _buildSections(context),
              pieTouchData: PieTouchData(
                touchCallback: (e, r) {
                  if (e is FlLongPressEnd || e is FlPanEndEvent) return;
                  final idx = r?.touchedSection?.touchedSectionIndex;
                  if (idx != null && onTap != null) onTap!(idx);
                },
              ),
            ),
          ),
          Builder(builder: (context) {
            if (selectedIndex != null && selectedIndex! < data.length) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${data[selectedIndex!]['category']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${(data[selectedIndex!]['amount'] as double).toStringAsFixed(2)}'),
                ],
              );
            } else {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Total Spent', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(total.toStringAsFixed(2)),
                ],
              );
            }
          }),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(BuildContext ctx) {
    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.red,
      Colors.indigo,
      Colors.teal,
      Colors.pink,
    ];
    return data.asMap().entries.map((entry) {
      final idx = entry.key;
      final e = entry.value;
      final isSelected = selectedIndex == idx;
      return PieChartSectionData(
        color: colors[idx % colors.length],
        value: (e['amount'] as double),
        radius: isSelected ? 56 : 48,
        title: '',
      );
    }).toList();
  }
}
