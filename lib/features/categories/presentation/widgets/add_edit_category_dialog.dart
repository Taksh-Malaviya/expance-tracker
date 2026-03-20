import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_enums.dart';
import '../providers/category_providers.dart';

class AddEditCategoryDialog extends ConsumerStatefulWidget {
  final CategoryEntity? category;

  const AddEditCategoryDialog({super.key, this.category});

  @override
  ConsumerState<AddEditCategoryDialog> createState() =>
      _AddEditCategoryDialogState();
}

class _AddEditCategoryDialogState extends ConsumerState<AddEditCategoryDialog> {
  final List<String> _emojis = const [
    '🍔',
    '🛒',
    '🚗',
    '🛍️',
    '🎬',
    '💡',
    '🏥',
    '📚',
    '✈️',
    '⛽',
    '🏠',
    '👕',
    '📱',
    '🎮',
    '🏋️',
    '🎨',
    '🐾',
    '🌿',
    '🎁',
    '🎂',
    '💰',
    '💸',
    '📈',
    '📉',
    '🏦',
    '💳',
    '🏢',
    '🏗️',
    '🛠️',
    '⚙️',
  ];

  final List<Color> _colors = const [
    Color(0xFFF44336),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF673AB7),
    Color(0xFF3F51B5),
    Color(0xFF2196F3),
    Color(0xFF03A9F4),
    Color(0xFF00BCD4),
    Color(0xFF009688),
    Color(0xFF4CAF50),
    Color(0xFF8BC34A),
    Color(0xFFFFEB3B),
    Color(0xFFFFC107),
    Color(0xFFFF9800),
    Color(0xFFFF5722),
    Color(0xFF795548),
    Color(0xFF9E9E9E),
    Color(0xFF607D8B),
  ];

  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    Future.microtask(() {
      ref
          .read(addEditCategoryFormProvider.notifier)
          .initialize(widget.category);
      if (widget.category != null) {
        _nameController.text = widget.category!.name;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final isEditing = widget.category != null;
    final user = ref.watch(currentUserProvider);

    final state = ref.watch(addEditCategoryFormProvider);
    final notifier = ref.read(addEditCategoryFormProvider.notifier);

    return Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? 'Edit Category' : 'New Category',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Name Input
            TextField(
              controller: _nameController,
              onChanged: notifier.onNameChanged,
              decoration: InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g. Subscriptions',
                errorText: state.error,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              autofocus: !isEditing,
            ),
            const SizedBox(height: 24),

            // Icon Selection
            Text('Select Icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _emojis.length,
                itemBuilder: (context, index) {
                  final emoji = _emojis[index];
                  final isSelected = emoji == state.icon;
                  return InkWell(
                    onTap: () => notifier.onIconChanged(emoji),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colors.accentSoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Color Selection
            Text('Select Color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _colors.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final color = _colors[index];
                  final isSelected = color.value == state.color.value;
                  return InkWell(
                    onTap: () => notifier.onColorChanged(color),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: colors.text, width: 2)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Transaction Type selection
            Text('Transaction Type', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Expense'),
                  selected: state.selectedTypes.contains(TransactionType.debit),
                  selectedColor: colors.accentSoft,
                  onSelected: (_) => notifier.toggleType(TransactionType.debit),
                ),
                FilterChip(
                  label: const Text('Income'),
                  selected: state.selectedTypes.contains(
                    TransactionType.credit,
                  ),
                  selectedColor: colors.accentSoft,
                  onSelected: (_) =>
                      notifier.toggleType(TransactionType.credit),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            if (user == null) return;
                            final success = await notifier.save(
                              user.uid,
                              widget.category,
                            );
                            if (success && context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: state.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'Update' : 'Create'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
