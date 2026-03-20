import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class EmptyTransactionsView extends StatelessWidget {
  const EmptyTransactionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surface2,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 40,
                color: colors.textDim,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.textSub,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your detected transactions will appear here.',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
