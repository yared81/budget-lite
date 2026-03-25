import 'package:flutter/material.dart';
import '../colors.dart';
import 'core_widgets.dart';

/// Open a styled bottom sheet like the budget app
Future<T?> openBottomSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
  bool showDragHandle = true,
  double? maxHeight,
}) async {
  return showModalBottomSheet<T>(
    context: context,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return BottomSheetContainer(
        showDragHandle: showDragHandle,
        maxHeight: maxHeight,
        child: child,
      );
    },
  );
}

/// Container for bottom sheet content
class BottomSheetContainer extends StatelessWidget {
  const BottomSheetContainer({
    super.key,
    required this.child,
    this.showDragHandle = true,
    this.maxHeight,
  });

  final Widget child;
  final bool showDragHandle;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      constraints: BoxConstraints(
        maxHeight: maxHeight ?? screenHeight * 0.85,
      ),
      decoration: BoxDecoration(
        color: _getBottomSheetColor(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDragHandle) ...[
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: bottomPadding +
                      MediaQuery.of(context).padding.bottom +
                      16),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBottomSheetColor(BuildContext context) {
    return dynamicPastel(
      context,
      Theme.of(context).colorScheme.secondaryContainer,
      amountDark: 0.3,
      amountLight: 0.6,
    );
  }
}

/// Styled popup framework for bottom sheets
class PopupFramework extends StatelessWidget {
  const PopupFramework({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.hasPadding = true,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final bool hasPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: hasPadding
          ? const EdgeInsets.symmetric(horizontal: 18, vertical: 8)
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 28,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFont(
                        text: title!,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        TextFont(
                          text: subtitle!,
                          fontSize: 14,
                          textColor: AppColors.getTextLight(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

/// Confirmation bottom sheet
Future<bool> showConfirmationSheet(
  BuildContext context, {
  required String title,
  String? description,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  IconData? icon,
  Color? confirmColor,
}) async {
  final result = await openBottomSheet<bool>(
    context,
    child: PopupFramework(
      title: title,
      subtitle: description,
      icon: icon,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: cancelText,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  textColor: Theme.of(context).colorScheme.onSurface,
                  onTap: () => Navigator.pop(context, false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: confirmText,
                  color: confirmColor ?? Theme.of(context).colorScheme.primary,
                  textColor: Colors.white,
                  onTap: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}
