import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction_enums.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../providers/add_edit_transaction_provider.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class AddEditTransactionPage extends ConsumerStatefulWidget {
  final String? transactionId;
  const AddEditTransactionPage({super.key, this.transactionId});

  @override
  ConsumerState<AddEditTransactionPage> createState() =>
      _AddEditTransactionPageState();
}

class _AddEditTransactionPageState
    extends ConsumerState<AddEditTransactionPage> {
  final _merchantController = TextEditingController();
  final _noteController = TextEditingController();
  final _merchantFocusNode = FocusNode();
  final _noteFocusNode = FocusNode();
  final _isTextFieldFocused = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();

    // Hide the custom keypad whenever a text field gains focus (system keyboard opens).
    _merchantFocusNode.addListener(_onFocusChanged);
    _noteFocusNode.addListener(_onFocusChanged);

    // Sync text controllers with state changes (e.g. when loading a transaction).
    ref.listenManual(addEditTransactionProvider.select((s) => s.merchant), (
      _,
      merchant,
    ) {
      if (_merchantController.text != merchant) {
        _merchantController.text = merchant;
        _merchantController.selection = TextSelection.collapsed(
          offset: merchant.length,
        );
      }
    });
    ref.listenManual(addEditTransactionProvider.select((s) => s.note), (
      _,
      note,
    ) {
      if (_noteController.text != note) {
        _noteController.text = note;
        _noteController.selection = TextSelection.collapsed(
          offset: note.length,
        );
      }
    });

    // Navigate or show error when save completes.
    ref.listenManual(addEditTransactionProvider.select((s) => s.saveResult), (
      _,
      result,
    ) {
      if (!mounted) return;
      if (result is SaveSuccess) {
        context.pop();
      } else if (result is SaveError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result.message)));
      }
    });

    if (widget.transactionId != null) {
      // Schedule load after first frame so the provider is ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final user = ref.read(currentUserProvider);
        if (user == null) return;
        ref
            .read(addEditTransactionProvider.notifier)
            .loadTransaction(user.uid, widget.transactionId!);
      });
    }
  }

  void _onFocusChanged() {
    _isTextFieldFocused.value =
        _merchantFocusNode.hasFocus || _noteFocusNode.hasFocus;
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _noteController.dispose();
    _merchantFocusNode.removeListener(_onFocusChanged);
    _noteFocusNode.removeListener(_onFocusChanged);
    _merchantFocusNode.dispose();
    _noteFocusNode.dispose();
    _isTextFieldFocused.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final notifier = ref.read(addEditTransactionProvider.notifier);
    final state = ref.watch(addEditTransactionProvider);
    final categories = ref.watch(watchCategoriesProvider).value ?? [];

    final currentCategory = categories.any((c) => c.id == state.categoryId)
        ? categories.firstWhere((c) => c.id == state.categoryId)
        : null;

    if (state.isLoading && widget.transactionId != null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(
          widget.transactionId == null ? 'Add Transaction' : 'Edit Transaction',
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // ─── Amount Display ───────────────────────────────
                  GestureDetector(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      notifier.closeCategoryPicker();
                    },
                    child: Text(
                      '₹${state.amountStr}',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: state.type == TransactionType.debit
                            ? colors.red
                            : colors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ─── Type Toggle ──────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _TypeChip(
                        label: 'Expense',
                        isSelected: state.type == TransactionType.debit,
                        selectedColor: colors.red,
                        onTap: () =>
                            notifier.onTypeChanged(TransactionType.debit),
                      ),
                      const SizedBox(width: 12),
                      _TypeChip(
                        label: 'Income',
                        isSelected: state.type == TransactionType.credit,
                        selectedColor: colors.accent,
                        onTap: () =>
                            notifier.onTypeChanged(TransactionType.credit),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // ─── Form Fields ──────────────────────────────────
                  TextField(
                    controller: _merchantController,
                    focusNode: _merchantFocusNode,
                    onChanged: notifier.onMerchantChanged,
                    decoration: const InputDecoration(
                      labelText: 'Merchant',
                      hintText: 'e.g. Starbucks, Amazon',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ─── Category Selector ────────────────────────────
                  Semantics(
                    button: true,
                    label:
                        'Category: ${currentCategory?.name ?? 'Loading'}. Tap to change.',
                    child: GestureDetector(
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        notifier.openCategoryPicker();
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
                        ),
                        child: Text(
                          currentCategory != null
                              ? '${currentCategory.icon}  ${currentCategory.name}'
                              : 'Select Category',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _noteController,
                    focusNode: _noteFocusNode,
                    onChanged: notifier.onNoteChanged,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      hintText: 'What was this for?',
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // ─── Bottom Panel (Keypad or Category Picker) ─────
          ValueListenableBuilder<bool>(
            valueListenable: _isTextFieldFocused,
            builder: (context, isTextFieldFocused, _) {
              if (isTextFieldFocused) return const SizedBox.shrink();
              return state.showCategoryPicker
                  ? _buildCategoryPanel(
                      colors,
                      theme,
                      state,
                      notifier,
                      categories,
                    )
                  : _buildKeypadPanel(colors, notifier);
            },
          ),

          // ─── Save Button (always visible) ─────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            color: colors.bg,
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () => notifier.save(widget.transactionId),
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Transaction'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadPanel(
    AppColors colors,
    AddEditTransactionNotifier notifier,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          _buildKeypadRow(['1', '2', '3'], notifier),
          _buildKeypadRow(['4', '5', '6'], notifier),
          _buildKeypadRow(['7', '8', '9'], notifier),
          _buildKeypadRow(['00', '0', 'delete'], notifier),
        ],
      ),
    );
  }

  Widget _buildCategoryPanel(
    AppColors colors,
    ThemeData theme,
    AddEditTransactionState state,
    AddEditTransactionNotifier notifier,
    List<CategoryEntity> categories,
  ) {
    final available = categories
        .where((c) => c.suggestedTypes.contains(state.type.name))
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ─── Header ──────────────────────────────────────────
          Row(
            children: [
              Text(
                'Select Category',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: notifier.closeCategoryPicker,
                child: Icon(
                  Icons.keyboard_hide_rounded,
                  color: colors.textSub,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // ─── Category Grid ────────────────────────────────────
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: available.length,
              itemBuilder: (context, index) {
                final cat = available[index];
                final isSelected = state.categoryId == cat.id;
                return GestureDetector(
                  onTap: () => notifier.onCategorySelected(cat.id),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.accentSoft : colors.bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? colors.accent : colors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cat.icon, style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 2),
                        Flexible(
                          child: Text(
                            cat.name,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isSelected
                                  ? colors.accent
                                  : colors.textSub,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadRow(
    List<String> keys,
    AddEditTransactionNotifier notifier,
  ) {
    return Row(
      children: keys.map((key) {
        if (key == 'delete') {
          return Expanded(
            child: InkWell(
              onTap: notifier.onBackspace,
              child: const SizedBox(
                height: 54,
                child: Center(child: Icon(Icons.backspace_outlined, size: 20)),
              ),
            ),
          );
        }
        return Expanded(
          child: InkWell(
            onTap: () => notifier.onNumberPressed(key),
            child: SizedBox(
              height: 54,
              child: Center(
                child: Text(
                  key,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? selectedColor : colors.border),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isSelected ? Colors.white : colors.textSub,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
