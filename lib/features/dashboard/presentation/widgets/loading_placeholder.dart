import 'package:flutter/material.dart';

class LoadingPlaceholder extends StatelessWidget {
  final double width;
  final double height;

  const LoadingPlaceholder({
    super.key,
    this.width = double.infinity,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
