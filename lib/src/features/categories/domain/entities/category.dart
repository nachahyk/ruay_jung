import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';

class Category {
  const Category({required this.id, required this.name, required this.kind, this.color});

  final String id;
  final String name;
  final TransactionKind kind;

  /// The color picked for this category, as '#RRGGBB'; `null` means the
  /// app's automatic color for it.
  final String? color;

  Category copyWith({String? color}) => Category(id: id, name: name, kind: kind, color: color ?? this.color);
}
