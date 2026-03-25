import 'package:flutter/material.dart';
import 'core_widgets.dart';

class SelectColor extends StatefulWidget {
  const SelectColor({
    super.key,
    required this.setSelectedColor,
    this.selectedColor,
    this.next,
  });

  final Function(Color) setSelectedColor;
  final Color? selectedColor;
  final VoidCallback? next;

  @override
  State<SelectColor> createState() => _SelectColorState();
}

class _SelectColorState extends State<SelectColor> {
  Color? selectedColor;

  @override
  void initState() {
    super.initState();
    selectedColor = widget.selectedColor;
  }

  List<Color> get selectableColors => [
        Colors.green.shade400,
        Colors.teal.shade400,
        Colors.cyan.shade400,
        Colors.blue.shade400,
        Colors.indigo.shade400,
        Colors.deepPurple.shade400,
        Colors.purple.shade400,
        Colors.red.shade400,
        Colors.orange.shade400,
        Colors.yellow.shade700,
        Colors.deepOrange.shade400,
        Colors.brown.shade400,
        Colors.grey.shade400,
        Colors.blueGrey.shade400,
      ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: selectableColors.map((color) {
          final isSelected = selectedColor?.value == color.value;
          return ColorIcon(
            color: color,
            isSelected: isSelected,
            onTap: () {
              setState(() {
                selectedColor = color;
              });
              widget.setSelectedColor(color);
              if (widget.next != null) {
                Future.delayed(const Duration(milliseconds: 100), widget.next);
              }
            },
          );
        }).toList(),
      ),
    );
  }
}

class ColorIcon extends StatelessWidget {
  const ColorIcon({
    super.key,
    required this.color,
    required this.isSelected,
    required this.onTap,
    this.size = 50,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? color : Colors.transparent,
          width: 3,
        ),
      ),
      child: Tappable(
        onTap: onTap,
        color: color,
        borderRadius: size / 2,
        child: isSelected
            ? const Center(
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 20,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
