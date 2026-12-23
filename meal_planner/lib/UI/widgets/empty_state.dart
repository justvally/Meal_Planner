import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'app_button.dart';

class EmptyState extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> children = [
      Text(
        message,
        textAlign: TextAlign.center,
        style: AppTheme.subtle.copyWith(fontSize: 15),
      ),
    ];

    if (actionLabel != null && onAction != null) {
      children.add(const SizedBox(height: 16));
      children.add(AppButton(label: actionLabel!, onPressed: onAction, isOutlined: true));
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}
