import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/transaction_enums.dart';
import '../../../categories/presentation/providers/category_providers.dart';

// ─── Save Result ──────────────────────────────────────────────────────────────

sealed class SaveResult {
  const SaveResult();
}

class SaveIdle extends SaveResult {
  const SaveIdle();
}

class SaveSuccess extends SaveResult {
  const SaveSuccess();
}

class SaveError extends SaveResult {
  final String message;
  const SaveError(this.message);
}

// ─── State ────────────────────────────────────────────────────────────────────

class AddEditTransactionState {
  final String amountStr;
  final TransactionType type;
  final String categoryId;
  final DateTime date;
  final bool isLoading;
  final bool showCategoryPicker;
  final String merchant;
  final String note;
  final SaveResult saveResult;

  AddEditTransactionState({
    this.amountStr = '0',
    this.type = TransactionType.debit,
    this.categoryId = '',
    DateTime? date,
    this.isLoading = false,
    this.showCategoryPicker = false,
    this.merchant = '',
    this.note = '',
    this.saveResult = const SaveIdle(),
  }) : date = date ?? DateTime.now();

  AddEditTransactionState copyWith({
    String? amountStr,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
    bool? isLoading,
    bool? showCategoryPicker,
    String? merchant,
    String? note,
    SaveResult? saveResult,
  }) {
    return AddEditTransactionState(
      amountStr: amountStr ?? this.amountStr,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      isLoading: isLoading ?? this.isLoading,
      showCategoryPicker: showCategoryPicker ?? this.showCategoryPicker,
      merchant: merchant ?? this.merchant,
      note: note ?? this.note,
      saveResult: saveResult ?? this.saveResult,
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AddEditTransactionNotifier extends Notifier<AddEditTransactionState> {
  @override
  AddEditTransactionState build() => AddEditTransactionState();

  void onNumberPressed(String value) {
    final current = state.amountStr;
    state = state.copyWith(amountStr: current == '0' ? value : current + value);
  }

  void onBackspace() {
    final current = state.amountStr;
    state = state.copyWith(
      amountStr: current.length <= 1
          ? '0'
          : current.substring(0, current.length - 1),
    );
  }

  void onTypeChanged(TransactionType newType) async {
    final categories = await ref.read(categoryListProvider.future);
    final available = categories
        .where((c) => c.suggestedTypes.contains(newType.name))
        .toList();

    String newCategoryId = state.categoryId;
    if (available.isNotEmpty) {
      final currentCategoryObj = categories.any((c) => c.id == state.categoryId)
          ? categories.firstWhere((c) => c.id == state.categoryId)
          : null;

      if (currentCategoryObj == null ||
          !currentCategoryObj.suggestedTypes.contains(newType.name)) {
        newCategoryId = available.first.id;
      }
    }

    state = state.copyWith(type: newType, categoryId: newCategoryId);
  }

  void onCategorySelected(String categoryId) {
    state = state.copyWith(categoryId: categoryId, showCategoryPicker: false);
  }

  void openCategoryPicker() {
    state = state.copyWith(showCategoryPicker: true);
  }

  void closeCategoryPicker() {
    state = state.copyWith(showCategoryPicker: false);
  }

  void onMerchantChanged(String value) {
    state = state.copyWith(merchant: value);
  }

  void onNoteChanged(String value) {
    state = state.copyWith(note: value);
  }

  void onDateChanged(DateTime date) {
    state = state.copyWith(date: date);
  }

  Future<void> loadTransaction(String userId, String transactionId) async {
    state = state.copyWith(isLoading: true);
    final result = await ref
        .read(getTransactionsUseCaseProvider)
        .call(userId: userId);

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        saveResult: SaveError(failure.message),
      ),
      (transactions) {
        final matches = transactions.where((t) => t.id == transactionId);
        if (matches.isEmpty) {
          state = state.copyWith(isLoading: false);
          return;
        }
        final tx = matches.first;
        state = state.copyWith(
          amountStr: tx.amount.toInt().toString(),
          type: tx.type,
          categoryId: tx.categoryId,
          date: tx.date,
          merchant: tx.merchant,
          note: tx.note ?? '',
          isLoading: false,
        );
      },
    );
  }

  Future<void> save(String? transactionId) async {
    // Reset any previous result so listeners always fire on retry.
    state = state.copyWith(saveResult: const SaveIdle());

    final amount = double.tryParse(state.amountStr) ?? 0;
    if (amount <= 0) {
      state = state.copyWith(
        saveResult: const SaveError('Please enter a valid amount'),
      );
      return;
    }

    if (state.merchant.isEmpty) {
      state = state.copyWith(
        saveResult: const SaveError('Please enter a merchant name'),
      );
      return;
    }

    state = state.copyWith(isLoading: true);
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final transaction = TransactionEntity(
      id: transactionId ?? const Uuid().v4(),
      userId: user.uid,
      amount: amount,
      type: state.type,
      categoryId: state.categoryId,
      merchant: state.merchant,
      date: state.date,
      note: state.note,
      rawMessage: 'Manual Entry',
      isManual: true,
    );

    final result = transactionId == null
        ? await ref.read(saveTransactionUseCaseProvider).call(transaction)
        : await ref.read(updateTransactionUseCaseProvider).call(transaction);

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        saveResult: SaveError(failure.message),
      ),
      (_) => state = state.copyWith(
        isLoading: false,
        saveResult: const SaveSuccess(),
      ),
    );
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final addEditTransactionProvider =
    NotifierProvider<AddEditTransactionNotifier, AddEditTransactionState>(
      AddEditTransactionNotifier.new,
    );
