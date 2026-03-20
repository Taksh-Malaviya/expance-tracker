import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/category_entity.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories(String userId);
  Future<Either<Failure, void>> saveCategory(CategoryEntity category);
  Future<Either<Failure, void>> updateCategory(CategoryEntity category);
  Future<Either<Failure, void>> deleteCategory(String categoryId);
  Stream<List<CategoryEntity>> watchCategories(String userId);
  Future<Either<Failure, void>> initializeDefaultCategories(String userId);
}
