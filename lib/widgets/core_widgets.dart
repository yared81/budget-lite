import 'package:flutter/material.dart';
import '../colors.dart';

/// Tappable widget with ink splash effect like the budget app
class Tappable extends StatelessWidget {
  const Tappable({
    super.key,
    this.onTap,
    this.onLongPress,
    this.borderRadius = 0,
    this.customBorderRadius,
    this.color,
    required this.child,
    this.disable = false,
    this.inkColor,
  });

  final double borderRadius;
  final BorderRadius? customBorderRadius;
  final VoidCallback? onTap;
  final Color? color;
  final Widget child;
  final VoidCallback? onLongPress;
  final bool disable;
  final Color? inkColor;

  @override
  Widget build(BuildContext context) {
    if (disable) return child;
    return Material(
      color: color ?? Theme.of(context).colorScheme.surface,
      borderRadius: customBorderRadius ?? BorderRadius.circular(borderRadius),
      child: InkWell(
        splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
        borderRadius: customBorderRadius ?? BorderRadius.circular(borderRadius),
        onTap: onTap,
        onLongPress: onLongPress,
        splashColor: inkColor,
        highlightColor: inkColor,
        child: child,
      ),
    );
  }
}

/// Custom styled text widget like budget app's TextFont
class TextFont extends StatelessWidget {
  const TextFont({
    super.key,
    required this.text,
    this.fontSize = 16,
    this.fontWeight = FontWeight.normal,
    this.textColor,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? textColor;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Avenir',
        fontFamilyFallback: const ['Inter'],
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: textColor ?? Theme.of(context).textTheme.bodyLarge?.color,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.ellipsis,
    );
  }
}

/// Styled button like budget app
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.textColor,
    this.icon,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    this.fontSize = 15,
  });

  final String label;
  final VoidCallback onTap;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final EdgeInsets padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ??
        dynamicPastel(context, Theme.of(context).colorScheme.primary,
            amount: 0.15);
    final labelColor =
        textColor ?? Theme.of(context).colorScheme.onPrimaryContainer;

    return Tappable(
      onTap: onTap,
      color: buttonColor,
      borderRadius: 20,
      child: Container(
        width: width,
        padding: padding,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: labelColor),
                const SizedBox(width: 8),
              ],
              TextFont(
                text: label,
                fontSize: fontSize,
                textColor: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon button with background
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 44,
    this.color,
    this.iconColor,
    this.padding,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color? color;
  final Color? iconColor;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      color: color ?? Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: 15,
      child: Container(
        height: size,
        width: size,
        margin: padding,
        child: Icon(
          icon,
          color:
              iconColor ?? Theme.of(context).colorScheme.onSecondaryContainer,
          size: size * 0.5,
        ),
      ),
    );
  }
}

/// Floating action button styled like budget app
class AppFAB extends StatelessWidget {
  const AppFAB({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.color,
    this.iconColor,
    this.size = 60,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? color;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fabColor = color ?? Theme.of(context).colorScheme.secondary;
    final fabIconColor = iconColor ?? Theme.of(context).colorScheme.onSecondary;

    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(18),
        color: fabColor,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: fabIconColor, size: size * 0.45),
          ),
        ),
      ),
    );
  }
}

/// Simple outlined container
class OutlinedContainer extends StatelessWidget {
  const OutlinedContainer({
    super.key,
    required this.child,
    this.filled = false,
    this.borderRadius = 15,
  });

  final Widget child;
  final bool filled;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
          width: 1.5,
        ),
        color: filled
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      ),
    );
  }
}
