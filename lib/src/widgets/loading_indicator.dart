import 'package:flutter/material.dart';

/// Circular loading indicator
class LoadingIndicator extends StatelessWidget {
  /// Size of the indicator
  final double? size;

  /// Color of the indicator
  final Color? color;

  /// Width of the indicator stroke
  final double? strokeWidth;

  /// Label to display below the indicator
  final String? label;

  /// Creates a [LoadingIndicator]
  const LoadingIndicator({
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final indicator = SizedBox(
      width: size ?? 40,
      height: size ?? 40,
      child: CircularProgressIndicator(
        color: color ?? theme.colorScheme.primary,
        strokeWidth: strokeWidth ?? 4,
      ),
    );

    if (label != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(height: 16.0),
          Text(label!, style: theme.textTheme.bodyMedium),
        ],
      );
    }

    return indicator;
  }
}
