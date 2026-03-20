import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../transactions/domain/entities/transaction_enums.dart';
import '../providers/dashboard_period_provider.dart';
import '../providers/dashboard_providers.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class CategorySpending {
  final CategoryEntity category;
  final double amount;
  final double percentage;

  CategorySpending({
    required this.category,
    required this.amount,
    required this.percentage,
  });
}

final categorySpendingProvider = Provider<AsyncValue<List<CategorySpending>>>((
  ref,
) {
  final period = ref.watch(dashboardPeriodProvider);
  final categoriesAsync = ref.watch(watchCategoriesProvider);

  return ref.watch(dashboardTransactionsProvider).whenData((transactions) {
    if (categoriesAsync.value == null) return [];
    final categories = categoriesAsync.value!;

    final Map<String, double> categoryTotals = {};
    double totalExpense = 0;

    for (final tx in transactions) {
      final inPeriod =
          !tx.date.isBefore(period.start) && tx.date.isBefore(period.end);
      if (tx.type == TransactionType.debit && inPeriod) {
        categoryTotals[tx.categoryId] =
            (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
        totalExpense += tx.amount;
      }
    }

    if (totalExpense == 0) return [];

    final spendingList = categoryTotals.entries.map((entry) {
      final category = categories.any((c) => c.id == entry.key)
          ? categories.firstWhere((c) => c.id == entry.key)
          : CategoryEntity(
              id: entry.key,
              userId: '',
              name: 'Unknown',
              icon: '❓',
              colorHex: '#9E9E9E',
              suggestedTypes: ['debit'],
            );

      return CategorySpending(
        category: category,
        amount: entry.value,
        percentage: (entry.value / totalExpense) * 100,
      );
    }).toList();

    // Sort by amount descending
    spendingList.sort((a, b) => b.amount.compareTo(a.amount));

    return spendingList;
  });
});
