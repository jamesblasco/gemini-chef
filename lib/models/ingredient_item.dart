/// A single ingredient item for the recipe preparation board.
class IngredientItem {
  const IngredientItem({
    required this.id,
    required this.name,
    required this.amount,
    this.unit = '',
    this.notes = '',
    required this.imageQuery,
    this.isChecked = false,
  });

  factory IngredientItem.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final rawName = (json['name'] as String?)?.trim();
    final safeName = (rawName != null && rawName.isNotEmpty) ? rawName : 'Ingredient ${index + 1}';
    final rawId = (json['id'] as String?)?.trim();
    final rawImageQuery = (json['imageQuery'] as String?)?.trim();
    return IngredientItem(
      id: (rawId != null && rawId.isNotEmpty) ? rawId : 'ing_$index',
      name: safeName,
      amount: json['amount']?.toString() ?? '',
      unit: (json['unit'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
      imageQuery: (rawImageQuery != null && rawImageQuery.isNotEmpty) ? rawImageQuery : safeName,
      isChecked: json['isChecked'] == true,
    );
  }

  final String id;
  final String name;
  final String amount;
  final String unit;
  final String notes;
  final String imageQuery;
  final bool isChecked;

  IngredientItem copyWith({bool? isChecked}) => IngredientItem(
    id: id,
    name: name,
    amount: amount,
    unit: unit,
    notes: notes,
    imageQuery: imageQuery,
    isChecked: isChecked ?? this.isChecked,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amount': amount,
    'unit': unit,
    'notes': notes,
    'imageQuery': imageQuery,
    'isChecked': isChecked,
  };

  String get quantityLabel => [
    if (amount.trim().isNotEmpty) amount.trim(),
    if (unit.trim().isNotEmpty) unit.trim(),
  ].join(' ');
}
