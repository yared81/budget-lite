import 'package:flutter/material.dart';
import '../colors.dart';
import '../models/category.dart';
import 'core_widgets.dart';
import 'bottom_sheet.dart';

/// Display a category icon with optional label
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 30,
    this.onTap,
    this.showLabel = false,
    this.labelSize = 11,
    this.padding = 12,
    this.borderRadius = 100, // Make it fully circular
    this.isSelected = false,
    this.selectedColor,
  });

  final Category category;
  final double size;
  final VoidCallback? onTap;
  final bool showLabel;
  final double labelSize;
  final double padding;
  final double borderRadius;
  final bool isSelected;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final categoryColor = HexColor(
      category.color,
      defaultColor: Theme.of(context).colorScheme.primary,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius + 4),
            border: Border.all(
              color: isSelected
                  ? (selectedColor ?? categoryColor)
                  : Colors.transparent,
              width: 3,
            ),
          ),
          padding: const EdgeInsets.all(2),
          child: Tappable(
            onTap: onTap,
            color: dynamicPastel(
              context,
              categoryColor,
              amountLight: 0.55,
              amountDark: 0.35,
            ),
            borderRadius: borderRadius,
            child: Container(
              width: size + padding,
              height: size + padding,
              padding: EdgeInsets.all(padding / 2),
              child: category.icon != null && category.icon!.isNotEmpty
                  ? Image.asset(
                      'assets/categories/${category.icon}',
                      width: size,
                      height: size,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.category_rounded,
                          size: size,
                          color: categoryColor,
                        );
                      },
                    )
                  : Icon(
                      Icons.category_rounded,
                      size: size,
                      color: categoryColor,
                    ),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 4),
          SizedBox(
            width: size + padding + 20,
            child: TextFont(
              text: category.name,
              fontSize: labelSize,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

/// Select a category from grid
class SelectCategorySheet extends StatelessWidget {
  const SelectCategorySheet({
    super.key,
    required this.categories,
    required this.onSelect,
    this.selectedId,
  });

  final List<Category> categories;
  final Function(Category) onSelect;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    return PopupFramework(
      title: 'Select Category',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 8,
          childAspectRatio: 0.85,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat.id == selectedId;
          final catColor = HexColor(
            cat.color,
            defaultColor: Theme.of(context).colorScheme.primary,
          );
          return CategoryIcon(
            category: cat,
            size: 38,
            showLabel: true,
            isSelected: isSelected,
            onTap: () {
              onSelect(cat);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}

/// Open category select bottom sheet
Future<Category?> openCategorySelect(
  BuildContext context, {
  required List<Category> categories,
  int? selectedId,
}) async {
  Category? result;
  await openBottomSheet<Category?>(
    context,
    child: SelectCategorySheet(
      categories: categories,
      selectedId: selectedId,
      onSelect: (cat) => result = cat,
    ),
  );
  return result;
}

/// A mini category chip/badge
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category, this.onTap});

  final Category category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final categoryColor = HexColor(
      category.color,
      defaultColor: Theme.of(context).colorScheme.primary,
    );

    return Tappable(
      onTap: onTap,
      color: dynamicPastel(
        context,
        categoryColor,
        amountLight: 0.7,
        amountDark: 0.5,
      ),
      borderRadius: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: categoryColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            TextFont(
              text: category.name,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }
}
