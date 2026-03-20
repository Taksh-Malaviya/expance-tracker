import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../dashboard/presentation/providers/dashboard_period_provider.dart';
import '../../../dashboard/presentation/widgets/period_selector_header.dart';
import '../widgets/empty_transactions_list_view.dart';
import '../widgets/transaction_list_date_header.dart';
import '../widgets/transaction_list_row.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final period = ref.watch(transactionsPeriodProvider);
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final transactionsStream = ref
        .watch(watchTransactionsUseCaseProvider)
        .call(user.uid);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {
              // TODO: Implement filters
            },
          ),
        ],
      ),
      body: StreamBuilder<List<TransactionEntity>>(
        stream: transactionsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final allTransactions = snapshot.data ?? [];

          // Filter transactions matching the selected period
          final filteredTransactions = allTransactions.where((tx) {
            return !tx.date.isBefore(period.start) &&
                tx.date.isBefore(period.end);
          }).toList();

          final groupedTransactions = _groupTransactionsByDate(
            filteredTransactions,
          );

          return Column(
            children: [
              PeriodSelectorHeader(
                period: period,
                colors: colors,
                periodProvider: transactionsPeriodProvider,
              ),
              // const SizedBox(height: 10),
              Expanded(
                child: filteredTransactions.isEmpty
                    ? const EmptyTransactionsListView()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: groupedTransactions.length,
                        itemBuilder: (context, index) {
                          final group = groupedTransactions[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TransactionListDateHeader(
                                date: group.date,
                                colors: colors,
                              ),
                              ...group.items.map(
                                (tx) => TransactionListRow(
                                  transaction: tx,
                                  colors: colors,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/add'),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  List<_TransactionGroup> _groupTransactionsByDate(
    List<TransactionEntity> transactions,
  ) {
    final Map<DateTime, List<TransactionEntity>> groups = {};

    for (final tx in transactions) {
      final date = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (!groups.containsKey(date)) {
        groups[date] = [];
      }
      groups[date]!.add(tx);
    }

    final sortedDates = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return sortedDates
        .map((date) => _TransactionGroup(date: date, items: groups[date]!))
        .toList();
  }
}

class _TransactionGroup {
  final DateTime date;
  final List<TransactionEntity> items;

  _TransactionGroup({required this.date, required this.items});
}
