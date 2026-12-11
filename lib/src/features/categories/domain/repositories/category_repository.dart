import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';

abstract class CategoryRepository {
  Future<List<Category>> fetchCategories();

  /// [color] is '#RRGGBB', or null for the automatic color.
  Future<Category> createCategory({required String name, required TransactionKind kind, String? color});

  Future<Category> updateCategoryColor({required String id, required String color});
}
