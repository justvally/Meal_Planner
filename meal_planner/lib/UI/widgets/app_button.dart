import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isOutlined;
  final double width;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isOutlined = false,
    this.width = 160,
  });

  @override
  Widget build(BuildContext context) {
    Widget button = isOutlined
        ? OutlinedButton(onPressed: onPressed, child: Text(label))
        : FilledButton(onPressed: onPressed, child: Text(label));

    return Center(
      heightFactor: 1,
      child: SizedBox(width: width, height: 44, child: button),
    );
  }
}
