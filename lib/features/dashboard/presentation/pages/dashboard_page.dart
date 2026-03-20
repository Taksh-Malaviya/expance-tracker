import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/dashboard_period_provider.dart';
import '../providers/dashboard_providers.dart';

import '../widgets/category_breakdown_chart.dart';
import '../widgets/empty_transactions_view.dart';
import '../widgets/loading_placeholder.dart';
import '../widgets/period_selector_header.dart';
import '../widgets/stat_pill.dart';
import '../widgets/transaction_row.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final recentAsync = ref.watch(recentTransactionsProvider);
    final period = ref.watch(dashboardPeriodProvider);
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ─── Period Selector Header ──────────────────────────────
            SliverToBoxAdapter(
              child: PeriodSelectorHeader(
                period: period,
                colors: colors,
                periodProvider: dashboardPeriodProvider,
              ),
            ),

            // ─── Balance Hero ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Balance',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.textSub,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    summaryAsync.when(
                      data: (summary) => Text(
                        NumberFormat.currency(
                          symbol: '₹',
                          decimalDigits: 0,
                        ).format(summary.totalBalance),
                        style: theme.textTheme.displayLarge,
                      ),
                      loading: () =>
                          const LoadingPlaceholder(width: 200, height: 40),
                      error: (_, _) => const Text(
                        '₹0',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Income & Expense Pills ──────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: summaryAsync.when(
                  data: (summary) => Row(
                    children: [
                      Expanded(
                        child: StatPill(
                          label: 'Income',
                          amount: summary.periodIncome,
                          isIncome: true,
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatPill(
                          label: 'Expenses',
                          amount: summary.periodExpenses,
                          isIncome: false,
                          colors: colors,
                        ),
                      ),
                    ],
                  ),
                  loading: () => const Row(
                    children: [
                      Expanded(child: LoadingPlaceholder(height: 80)),
                      SizedBox(width: 12),
                      Expanded(child: LoadingPlaceholder(height: 80)),
                    ],
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ),
            ),

            // ─── Category Breakdown Chart ────────────────────────────
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: CategoryBreakdownChart(),
              ),
            ),

            // ─── Recent Transactions Section Header ──────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Transactions',
                      style: theme.textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(transactionsPeriodProvider.notifier)
                            .sync(period);
                        context.go('/transactions');
                      },
                      child: Text(
                        'See All',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Recent Transactions List ────────────────────────────
            recentAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: EmptyTransactionsView(),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final tx = transactions[index];
                      final isLast = index == transactions.length - 1;
                      return TransactionRow(
                        transaction: tx,
                        colors: colors,
                        isLast: isLast,
                      );
                    }, childCount: transactions.length),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LoadingPlaceholder(height: 70),
                    ),
                    childCount: 3,
                  ),
                ),
              ),
              error: (err, _) =>
                  SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/add'),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}
