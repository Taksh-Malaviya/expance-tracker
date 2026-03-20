import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/entities/transaction_enums.dart';
import '../../../../features/categories/presentation/providers/category_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionRow extends ConsumerWidget {
  final TransactionEntity transaction;
  final AppColors colors;
  final bool isLast;

  const TransactionRow({
    super.key,
    required this.transaction,
    required this.colors,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isExpense = transaction.type == TransactionType.debit;

    final categoriesAsync = ref.watch(watchCategoriesProvider);
    final categories = categoriesAsync.value ?? [];
    final category = categories.any((c) => c.id == transaction.categoryId)
        ? categories.firstWhere((c) => c.id == transaction.categoryId)
        : null;

    return InkWell(
      onTap: () => context.push('/transactions/edit/${transaction.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            // Category Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  category?.icon ?? (categoriesAsync.isLoading ? '📂' : '❓'),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Merchant & Category
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.merchant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category?.name ??
                        (categoriesAsync.isLoading ? 'Loading...' : 'Unknown'),
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),

            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isExpense ? '−' : '+'}${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(transaction.amount)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isExpense ? colors.red : colors.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMM dd').format(transaction.date),
                  style: theme.textTheme.labelMedium?.copyWith(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
