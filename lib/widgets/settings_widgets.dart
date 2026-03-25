import 'package:flutter/material.dart';
import '../colors.dart';
import 'core_widgets.dart';

/// Settings container like budget app
class SettingsContainer extends StatelessWidget {
  const SettingsContainer({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.afterWidget,
    this.onTap,
    this.onLongPress,
    this.iconColor,
    this.showChevron = false,
    this.isOutlined = false,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Widget? afterWidget;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? iconColor;
  final bool showChevron;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 28,
              color: iconColor ?? Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFont(
                  text: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                if (description != null) ...[
                  const SizedBox(height: 3),
                  TextFont(
                    text: description!,
                    fontSize: 14,
                    textColor: AppColors.getTextLight(context),
                    maxLines: 3,
                  ),
                ],
              ],
            ),
          ),
          if (afterWidget != null) afterWidget!,
          if (showChevron)
            Icon(
              Icons.chevron_right_rounded,
              size: 28,
              color: Theme.of(context).colorScheme.secondary,
            ),
        ],
      ),
    );

    if (isOutlined) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Tappable(
          onTap: onTap,
          onLongPress: onLongPress,
          color: Colors.transparent,
          borderRadius: 12,
          child: content,
        ),
      );
    }

    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      color: Colors.transparent,
      borderRadius: 15,
      child: content,
    );
  }
}

/// Settings container that opens a page
class SettingsContainerOpenPage extends StatelessWidget {
  const SettingsContainerOpenPage({
    super.key,
    required this.title,
    required this.openPage,
    this.description,
    this.icon,
  });

  final String title;
  final Widget openPage;
  final String? description;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SettingsContainer(
      title: title,
      description: description,
      icon: icon,
      showChevron: true,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => openPage),
        );
      },
    );
  }
}

/// Settings container with switch
class SettingsContainerSwitch extends StatefulWidget {
  const SettingsContainerSwitch({
    super.key,
    required this.title,
    required this.onSwitched,
    this.description,
    this.icon,
    this.initialValue = false,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final bool initialValue;
  final Function(bool) onSwitched;

  @override
  State<SettingsContainerSwitch> createState() =>
      _SettingsContainerSwitchState();
}

class _SettingsContainerSwitchState extends State<SettingsContainerSwitch> {
  late bool value;

  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
  }

  void toggle() async {
    final result = await widget.onSwitched(!value);
    if (result != false) {
      setState(() => value = !value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContainer(
      title: widget.title,
      description: widget.description,
      icon: widget.icon,
      onTap: toggle,
      afterWidget: Switch(
        value: value,
        onChanged: (_) => toggle(),
        activeColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

/// Section header for settings
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 18, right: 18, top: 20, bottom: 8),
      child: TextFont(
        text: title.toUpperCase(),
        fontSize: 13,
        fontWeight: FontWeight.bold,
        textColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

/// Outlined button stacked like budget app
class OutlinedButtonStacked extends StatelessWidget {
  const OutlinedButtonStacked({
    super.key,
    required this.text,
    required this.onTap,
    this.icon,
    this.isSelected = false,
    this.activeColor,
  });

  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isSelected;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final themeColor = activeColor ?? Theme.of(context).colorScheme.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? themeColor
              : Theme.of(context).colorScheme.outline.withOpacity(0.3),
          width: isSelected ? 2 : 1.5,
        ),
        color: isSelected ? themeColor.withOpacity(0.1) : Colors.transparent,
      ),
      child: Tappable(
        onTap: onTap,
        color: Colors.transparent,
        borderRadius: 12,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 24,
                  color: isSelected
                      ? themeColor
                      : (activeColor ??
                          Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: TextFont(
                  text: text,
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  textColor: isSelected ? themeColor : null,
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle_rounded,
                  size: 22,
                  color: themeColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
