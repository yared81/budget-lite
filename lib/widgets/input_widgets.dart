import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../colors.dart';
import 'core_widgets.dart';
import 'bottom_sheet.dart';

/// Date picker tile that opens native date picker
class SelectDateTile extends StatelessWidget {
  const SelectDateTile({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.label = 'Date',
    this.firstDate,
    this.lastDate,
  });

  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final String label;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: () => _showDatePicker(context),
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 24,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: label,
                    fontSize: 12,
                    textColor: AppColors.getTextLight(context),
                  ),
                  const SizedBox(height: 2),
                  TextFont(
                    text: _formatDate(selectedDate),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 28,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Theme.of(context).colorScheme.primary,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      onDateSelected(date);
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    if (isToday) return 'Today';

    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

/// Time picker tile
class SelectTimeTile extends StatelessWidget {
  const SelectTimeTile({
    super.key,
    required this.selectedTime,
    required this.onTimeSelected,
    this.label = 'Time',
  });

  final TimeOfDay selectedTime;
  final Function(TimeOfDay) onTimeSelected;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: () => _showTimePicker(context),
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Row(
          children: [
            Icon(
              Icons.access_time_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: label,
                    fontSize: 12,
                    textColor: AppColors.getTextLight(context),
                  ),
                  const SizedBox(height: 2),
                  TextFont(
                    text: selectedTime.format(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 28,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showTimePicker(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (time != null) {
      onTimeSelected(time);
    }
  }
}

/// Styled text input field
class AppTextInput extends StatelessWidget {
  const AppTextInput({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor:
            Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
    );
  }
}

/// Amount input with currency formatting
class AmountInput extends StatelessWidget {
  const AmountInput({
    super.key,
    required this.controller,
    this.label = 'Amount',
    this.isExpense = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final bool isExpense;
  final Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    final color = isExpense
        ? AppColors.getExpenseColor(context)
        : AppColors.getIncomeColor(context);

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(
            isExpense ? Icons.remove_circle_rounded : Icons.add_circle_rounded,
            color: color,
            size: 28,
          ),
          const SizedBox(width: 12),
          TextFont(
            text: '\$',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            textColor: color,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'Avenir',
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: '0.00',
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// Date range selection
class SelectDateRange extends StatelessWidget {
  const SelectDateRange({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onRangeSelected,
  });

  final DateTime startDate;
  final DateTime endDate;
  final Function(DateTime start, DateTime end) onRangeSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SelectDateTile(
            label: 'From',
            selectedDate: startDate,
            onDateSelected: (date) => onRangeSelected(date, endDate),
            lastDate: endDate,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SelectDateTile(
            label: 'To',
            selectedDate: endDate,
            onDateSelected: (date) => onRangeSelected(startDate, date),
            firstDate: startDate,
          ),
        ),
      ],
    );
  }
}

/// Quick date range presets
Future<DateTimeRange?> showDateRangePresets(BuildContext context) {
  final now = DateTime.now();
  final presets = [
    (
      'Today',
      DateTimeRange(
        start: DateTime(now.year, now.month, now.day),
        end: DateTime(now.year, now.month, now.day, 23, 59, 59),
      )
    ),
    (
      'This Week',
      DateTimeRange(
        start: now.subtract(Duration(days: now.weekday - 1)),
        end: now,
      )
    ),
    (
      'This Month',
      DateTimeRange(
        start: DateTime(now.year, now.month, 1),
        end: now,
      )
    ),
    (
      'Last 30 Days',
      DateTimeRange(
        start: now.subtract(const Duration(days: 30)),
        end: now,
      )
    ),
    (
      'This Year',
      DateTimeRange(
        start: DateTime(now.year, 1, 1),
        end: now,
      )
    ),
    ('Custom Range', null),
  ];

  return openBottomSheet<DateTimeRange?>(
    context,
    child: PopupFramework(
      title: 'Select Date Range',
      icon: Icons.date_range_rounded,
      child: Column(
        children: presets.map((preset) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Tappable(
              onTap: () async {
                if (preset.$2 != null) {
                  Navigator.pop(context, preset.$2);
                } else {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDateRange: DateTimeRange(
                      start: now.subtract(const Duration(days: 7)),
                      end: now,
                    ),
                  );
                  if (range != null && context.mounted) {
                    Navigator.pop(context, range);
                  }
                }
              },
              borderRadius: 12,
              color: Theme.of(context)
                  .colorScheme
                  .secondaryContainer
                  .withOpacity(0.3),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFont(
                        text: preset.$1,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ),
  );
}
