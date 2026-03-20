import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../transactions/domain/entities/transaction_enums.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return CategoryRepositoryImpl(firestore: firestore);
});

final watchCategoriesProvider = StreamProvider<List<CategoryEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  appLogger.d('Watching categories for user: ${user.uid}');
  return ref.watch(categoryRepositoryProvider).watchCategories(user.uid);
});

final categoryListProvider = FutureProvider<List<CategoryEntity>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  final result = await ref
      .read(categoryRepositoryProvider)
      .getCategories(user.uid);
  return result.fold((l) => [], (r) => r);
});

final categoryInitializerProvider = FutureProvider<void>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return;

  appLogger.i('Initializing categories for user: ${user.uid}');
  final repository = ref.read(categoryRepositoryProvider);
  final result = await repository.getCategories(user.uid);

  await result.fold(
    (failure) async {
      appLogger.e('Failed to fetch categories: ${failure.message}');
    },
    (categories) async {
      if (categories.isEmpty) {
        appLogger.i('No categories found, creating defaults...');
        await repository.initializeDefaultCategories(user.uid);
        appLogger.i('Default categories initialized.');
      } else {
        appLogger.d('Categories already exist (${categories.length}).');
      }
    },
  );
});

// ─── Notifier ─────────────────────────────────────────────────────────────────

class CategoryState {
  final bool isLoading;
  final String? error;

  const CategoryState({this.isLoading = false, this.error});

  CategoryState copyWith({bool? isLoading, String? error}) {
    return CategoryState(isLoading: isLoading ?? this.isLoading, error: error);
  }
}

class CategoryNotifier extends Notifier<CategoryState> {
  @override
  CategoryState build() => const CategoryState();

  Future<void> addCategory(CategoryEntity category) async {
    state = state.copyWith(isLoading: true);
    final result = await ref
        .read(categoryRepositoryProvider)
        .saveCategory(category);
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure.message),
      (_) {
        ref.invalidate(watchCategoriesProvider);
        ref.invalidate(categoryListProvider);
        return state.copyWith(isLoading: false);
      },
    );
  }

  Future<void> updateCategory(CategoryEntity category) async {
    state = state.copyWith(isLoading: true);
    final result = await ref
        .read(categoryRepositoryProvider)
        .updateCategory(category);
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure.message),
      (_) {
        ref.invalidate(watchCategoriesProvider);
        ref.invalidate(categoryListProvider);
        return state.copyWith(isLoading: false);
      },
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    state = state.copyWith(isLoading: true);
    final result = await ref
        .read(categoryRepositoryProvider)
        .deleteCategory(categoryId);
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure.message),
      (_) {
        ref.invalidate(watchCategoriesProvider);
        ref.invalidate(categoryListProvider);
        return state.copyWith(isLoading: false);
      },
    );
  }
}

final categoryNotifierProvider =
    NotifierProvider<CategoryNotifier, CategoryState>(CategoryNotifier.new);

// ─── Add/Edit Category Form State ─────────────────────────────────────────────

class AddEditCategoryFormState {
  final String name;
  final String icon;
  final Color color;
  final List<TransactionType> selectedTypes;
  final bool isLoading;
  final String? error;

  const AddEditCategoryFormState({
    this.name = '',
    this.icon = '🍔',
    this.color = const Color(0xFFF44336),
    this.selectedTypes = const [TransactionType.debit],
    this.isLoading = false,
    this.error,
  });

  AddEditCategoryFormState copyWith({
    String? name,
    String? icon,
    Color? color,
    List<TransactionType>? selectedTypes,
    bool? isLoading,
    String? error,
  }) {
    return AddEditCategoryFormState(
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AddEditCategoryFormNotifier extends Notifier<AddEditCategoryFormState> {
  @override
  AddEditCategoryFormState build() => const AddEditCategoryFormState();

  void initialize(CategoryEntity? category) {
    if (category != null) {
      state = AddEditCategoryFormState(
        name: category.name,
        icon: category.icon,
        color: category.color,
        selectedTypes: category.suggestedTypes
            .map((e) => TransactionType.values.firstWhere((t) => t.name == e))
            .toList(),
      );
    } else {
      state = const AddEditCategoryFormState();
    }
  }

  void onNameChanged(String name) => state = state.copyWith(name: name);
  void onIconChanged(String icon) => state = state.copyWith(icon: icon);
  void onColorChanged(Color color) => state = state.copyWith(color: color);

  void toggleType(TransactionType type) {
    final types = List<TransactionType>.from(state.selectedTypes);
    if (types.contains(type)) {
      if (types.length > 1) types.remove(type);
    } else {
      types.add(type);
    }
    state = state.copyWith(selectedTypes: types);
  }

  Future<bool> save(String userId, CategoryEntity? existingCategory) async {
    if (state.name.trim().isEmpty) {
      state = state.copyWith(error: 'Please enter a category name');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final category = CategoryEntity(
      id: existingCategory?.id ?? const Uuid().v4(),
      userId: userId,
      name: state.name.trim(),
      icon: state.icon,
      colorHex: '0x${state.color.value.toRadixString(16).padLeft(8, '0')}',
      suggestedTypes: state.selectedTypes.map((t) => t.name).toList(),
    );

    final result = existingCategory == null
        ? await ref.read(categoryRepositoryProvider).saveCategory(category)
        : await ref.read(categoryRepositoryProvider).updateCategory(category);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        ref.invalidate(watchCategoriesProvider);
        ref.invalidate(categoryListProvider);
        return true;
      },
    );
  }
}

final addEditCategoryFormProvider =
    NotifierProvider<AddEditCategoryFormNotifier, AddEditCategoryFormState>(
      AddEditCategoryFormNotifier.new,
    );
