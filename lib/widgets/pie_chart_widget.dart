import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../colors.dart';
import '../models/category.dart';
import 'core_widgets.dart';

/// Pie chart wrapper styled like budget app
class SpendingPieChart extends StatefulWidget {
  const SpendingPieChart({
    super.key,
    required this.data,
    this.onSectionTap,
    this.size = 220,
    this.middleColor,
  });

  final List<CategorySpending> data;
  final Function(int index)? onSectionTap;
  final double size;
  final Color? middleColor;

  @override
  State<SpendingPieChart> createState() => _SpendingPieChartState();
}

class _SpendingPieChartState extends State<SpendingPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total =
        widget.data.fold<double>(0, (sum, item) => sum + item.amount.abs());

    if (widget.data.isEmpty || total == 0) {
      return _buildEmptyChart(context);
    }

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  if (event.isInterestedForInteractions &&
                      response?.touchedSection != null) {
                    final index = response!.touchedSection!.touchedSectionIndex;
                    if (event is FlTapUpEvent) {
                      setState(() {
                        touchedIndex = touchedIndex == index ? -1 : index;
                      });
                      widget.onSectionTap?.call(index);
                    }
                  }
                },
              ),
              sectionsSpace: 2,
              centerSpaceRadius: widget.size * 0.35,
              sections: _buildSections(total),
            ),
            swapAnimationDuration: const Duration(milliseconds: 500),
            swapAnimationCurve: Curves.easeOutCubic,
          ),
          // Inner circle decoration
          Container(
            width: widget.size * 0.55,
            height: widget.size * 0.55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.middleColor?.withOpacity(0.15) ??
                  Theme.of(context).colorScheme.surface.withOpacity(0.3),
            ),
          ),
          Container(
            width: widget.size * 0.45,
            height: widget.size * 0.45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  widget.middleColor ?? Theme.of(context).colorScheme.surface,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFont(
                    text: 'Total',
                    fontSize: 12,
                    textColor: AppColors.getTextLight(context),
                  ),
                  TextFont(
                    text: '\$${total.toStringAsFixed(0)}',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(double total) {
    return List.generate(widget.data.length, (i) {
      final item = widget.data[i];
      final isTouched = i == touchedIndex;
      final color = HexColor(
        item.category.color,
        defaultColor: categoryColors[i % categoryColors.length],
      );
      final percent = (item.amount.abs() / total * 100);

      return PieChartSectionData(
        value: item.amount.abs(),
        color: dynamicPastel(
          context,
          color,
          amountLight: isTouched ? 0.2 : 0.35,
          amountDark: isTouched ? 0.05 : 0.2,
        ),
        radius: isTouched ? widget.size * 0.28 : widget.size * 0.24,
        title: percent >= 5 ? '${percent.toStringAsFixed(0)}%' : '',
        titleStyle: TextStyle(
          fontSize: isTouched ? 14 : 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [
            Shadow(
              color: Colors.black26,
              blurRadius: 2,
            ),
          ],
        ),
        badgeWidget: isTouched ? _buildBadge(item, color) : null,
        badgePositionPercentageOffset: 1.1,
      );
    });
  }

  Widget _buildBadge(CategorySpending item, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFont(
        text: item.category.name,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildEmptyChart(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Center(
        child: Container(
          width: widget.size * 0.9,
          height: widget.size * 0.9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context)
                .colorScheme
                .secondaryContainer
                .withOpacity(0.3),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.pie_chart_outline_rounded,
                  size: 48,
                  color: AppColors.getTextLight(context),
                ),
                const SizedBox(height: 8),
                TextFont(
                  text: 'No data',
                  fontSize: 14,
                  textColor: AppColors.getTextLight(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Category spending data for pie chart
class CategorySpending {
  final Category category;
  final double amount;

  CategorySpending({
    required this.category,
    required this.amount,
  });
}

/// Pie chart legend
class PieChartLegend extends StatelessWidget {
  const PieChartLegend({
    super.key,
    required this.data,
    this.onItemTap,
    this.selectedIndex,
  });

  final List<CategorySpending> data;
  final Function(int index)? onItemTap;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(0, (sum, item) => sum + item.amount.abs());

    return Column(
      children: List.generate(data.length, (i) {
        final item = data[i];
        final percent = total > 0 ? (item.amount.abs() / total * 100) : 0;
        final color = HexColor(
          item.category.color,
          defaultColor: categoryColors[i % categoryColors.length],
        );
        final isSelected = i == selectedIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onItemTap?.call(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFont(
                      text: item.category.name,
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  TextFont(
                    text: '${percent.toStringAsFixed(1)}%',
                    fontSize: 13,
                    textColor: AppColors.getTextLight(context),
                  ),
                  const SizedBox(width: 12),
                  TextFont(
                    text: '\$${item.amount.abs().toStringAsFixed(2)}',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
