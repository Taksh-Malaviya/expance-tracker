import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../features/categories/domain/entities/category_entity.dart';
import '../providers/category_spending_provider.dart';
import 'loading_placeholder.dart';

class CategoryBreakdownChart extends ConsumerWidget {
  const CategoryBreakdownChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spendingAsync = ref.watch(categorySpendingProvider);
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    return spendingAsync.when(
      data: (spending) {
        if (spending.isEmpty) return const SizedBox.shrink();

        // Take top 5 for the donut, rest in "Others"
        final top5 = spending.take(5).toList();
        final others = spending
            .skip(5)
            .fold(0.0, (sum, item) => sum + item.amount);

        if (others > 0) {
          top5.add(
            CategorySpending(
              category: CategoryEntity(
                id: 'other',
                userId: '',
                name: 'Others',
                icon: '📁',
                colorHex: '#9E9E9E',
                suggestedTypes: ['debit'],
                isDefault: true,
              ),
              amount: others,
              percentage: 0,
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spending Breakdown',
                style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  SizedBox(
                    height: 140,
                    width: 140,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 40,
                        sections: top5.map((s) {
                          return PieChartSectionData(
                            color: s.category.color,
                            value: s.amount,
                            title: '',
                            radius: 18,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      children: top5
                          .map((s) => _LegendItem(spending: s, colors: colors))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const LoadingPlaceholder(height: 180),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final CategorySpending spending;
  final AppColors colors;

  const _LegendItem({required this.spending, required this.colors});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: spending.category.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              spending.category.name,
              style: theme.textTheme.labelMedium?.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            NumberFormat.compactCurrency(
              symbol: '₹',
              decimalDigits: 0,
            ).format(spending.amount),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.textSub,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
