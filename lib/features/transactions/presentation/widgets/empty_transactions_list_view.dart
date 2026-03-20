import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class EmptyTransactionsListView extends StatelessWidget {
  const EmptyTransactionsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_rounded, size: 64, color: colors.textDim),
          const SizedBox(height: 16),
          Text(
            'No transactions yet',
            style: theme.textTheme.titleMedium?.copyWith(color: colors.textSub),
          ),
          const SizedBox(height: 8),
          const Text('Your financial journey starts with the first entry.'),
        ],
      ),
    );
  }
}
