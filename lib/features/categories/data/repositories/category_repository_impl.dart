import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../transactions/domain/entities/transaction_enums.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final FirebaseFirestore _firestore;

  CategoryRepositoryImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(AppConstants.categoriesCollection);

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories(
    String userId,
  ) async {
    try {
      final snapshot = await _collection
          .where('userId', isEqualTo: userId)
          .get();
      final categories = snapshot.docs
          .map((doc) => CategoryModel.fromJson(doc.data()))
          .toList();
      return Right(categories);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveCategory(CategoryEntity category) async {
    try {
      final model = CategoryModel.fromEntity(category);
      await _collection.doc(model.id).set(model.toJson());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCategory(CategoryEntity category) async {
    try {
      final model = CategoryModel.fromEntity(category);
      await _collection.doc(model.id).update(model.toJson());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) async {
    try {
      await _collection.doc(categoryId).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<CategoryEntity>> watchCategories(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CategoryModel.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Future<Either<Failure, void>> initializeDefaultCategories(
    String userId,
  ) async {
    try {
      final batch = _firestore.batch();
      for (final enumValue in TransactionCategory.values) {
        final categoryId = '${userId}_${enumValue.name}';
        final category = CategoryModel(
          id: categoryId,
          userId: userId,
          name: enumValue.displayName,
          icon: enumValue.emoji,
          colorHex:
              '0x${enumValue.color.value.toRadixString(16).padLeft(8, '0')}',
          isDefault: true,
          suggestedTypes: enumValue.suggestedFor.map((t) => t.name).toList(),
        );
        batch.set(_collection.doc(categoryId), category.toJson());
      }

      await batch.commit();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
