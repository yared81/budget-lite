import 'package:flutter/material.dart';
import 'core_widgets.dart';

class MonthSelector extends StatefulWidget {
  const MonthSelector({
    super.key,
    required this.selectedDate,
    required this.onMonthSelected,
  });

  final DateTime selectedDate;
  final Function(DateTime) onMonthSelected;

  @override
  State<MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<MonthSelector> {
  late PageController _pageController;
  final int _initialPage = 1000;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final monthDiff = (widget.selectedDate.year - now.year) * 12 +
        (widget.selectedDate.month - now.month);
    _currentPage = _initialPage + monthDiff;
    _pageController = PageController(
      initialPage: _currentPage,
      viewportFraction: 0.35,
    );
  }

  @override
  void didUpdateWidget(MonthSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate.month != oldWidget.selectedDate.month ||
        widget.selectedDate.year != oldWidget.selectedDate.year) {
      final now = DateTime.now();
      final monthDiff = (widget.selectedDate.year - now.year) * 12 +
          (widget.selectedDate.month - now.month);
      final newPage = _initialPage + monthDiff;
      if (newPage != _currentPage) {
        _currentPage = newPage;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70, // Slightly taller for better spacing
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background thin line
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Container(
              height: 1,
              color: Theme.of(context).colorScheme.outline.withOpacity(0.05),
            ),
          ),
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              setState(() => _currentPage = index);
              final now = DateTime.now();
              final offset = index - _initialPage;
              final newDate = DateTime(now.year, now.month + offset, 1);
              widget.onMonthSelected(newDate);
            },
            itemBuilder: (context, index) {
              final now = DateTime.now();
              final offset = index - _initialPage;
              final monthDate = DateTime(now.year, now.month + offset, 1);
              final isSelected = index == _currentPage;

              return Center(
                child: Tappable(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  color: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextFont(
                        text: _monthName(monthDate.month),
                        fontSize: 16, // Consistent font size
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        textColor: isSelected
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.35),
                      ),
                      if (monthDate.year != now.year)
                        TextFont(
                          text: monthDate.year.toString(),
                          fontSize: 10,
                          textColor: isSelected
                              ? Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.5)
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.2),
                        ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              );
            },
          ),
          // Refined indicator
          Positioned(
            bottom: 12,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 40,
              height: 3.5,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return names[month - 1];
  }
}
