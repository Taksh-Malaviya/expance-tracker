import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/entities/transaction_enums.dart';
import 'dashboard_period_provider.dart';

class DashboardSummary {
  final double totalBalance;
  final double periodIncome;
  final double periodExpenses;

  const DashboardSummary({
    this.totalBalance = 0.0,
    this.periodIncome = 0.0,
    this.periodExpenses = 0.0,
  });
}

// ─── Shared transactions stream provider for the dashboard ───────────────────

/// A proper StreamProvider that watches all transactions for the current user.
/// Shared across all dashboard providers to avoid redundant Firestore listeners.
final dashboardTransactionsProvider = StreamProvider<List<TransactionEntity>>((
  ref,
) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();

  return ref.watch(watchTransactionsUseCaseProvider).call(user.uid);
});

// ─── Dashboard Summary ────────────────────────────────────────────────────────

/// Computes balance / income / expense totals from the live transaction stream,
/// filtered by the currently selected [CustomPeriod].
final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final period = ref.watch(dashboardPeriodProvider);

  return ref.watch(dashboardTransactionsProvider).whenData((transactions) {
    double balance = 0.0;
    double income = 0.0;
    double expense = 0.0;

    for (final tx in transactions) {
      // Total balance is always all-time
      if (tx.type == TransactionType.credit) {
        balance += tx.amount;
      } else if (tx.type == TransactionType.debit) {
        balance -= tx.amount;
      }

      // Period-filtered income / expense
      final inPeriod =
          !tx.date.isBefore(period.start) && tx.date.isBefore(period.end);
      if (inPeriod) {
        if (tx.type == TransactionType.credit) {
          income += tx.amount;
        } else if (tx.type == TransactionType.debit) {
          expense += tx.amount;
        }
      }
    }

    return DashboardSummary(
      totalBalance: balance,
      periodIncome: income,
      periodExpenses: expense,
    );
  });
});

// ─── Recent Transactions ──────────────────────────────────────────────────────

/// Returns the 5 most recent transactions within the selected period.
final recentTransactionsProvider =
    Provider<AsyncValue<List<TransactionEntity>>>((ref) {
      final period = ref.watch(dashboardPeriodProvider);

      return ref.watch(dashboardTransactionsProvider).whenData((transactions) {
        final periodTxns = transactions.where((tx) {
          return !tx.date.isBefore(period.start) &&
              tx.date.isBefore(period.end);
        }).toList();
        // Already sorted by repository by date desc
        return periodTxns.take(5).toList();
      });
    });
