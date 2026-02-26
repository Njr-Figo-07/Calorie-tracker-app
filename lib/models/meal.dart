class Meal {
  final int? id;
  final String name;
  final double calories;
  final double protein;
  final String servingUnit;

  const Meal({
    this.id,
    required this.name,
    required this.calories,
    required this.protein,
    this.servingUnit = 'serving',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'calories': calories,
        'protein': protein,
        'serving_unit': servingUnit,
      };

  factory Meal.fromMap(Map<String, dynamic> map) => Meal(
        id: map['id'] as int?,
        name: map['name'] as String,
        calories: (map['calories'] as num).toDouble(),
        protein: (map['protein'] as num).toDouble(),
        servingUnit: (map['serving_unit'] as String?) ?? 'serving',
      );

  Meal copyWith({
    int? id,
    String? name,
    double? calories,
    double? protein,
    String? servingUnit,
  }) =>
      Meal(
        id: id ?? this.id,
        name: name ?? this.name,
        calories: calories ?? this.calories,
        protein: protein ?? this.protein,
        servingUnit: servingUnit ?? this.servingUnit,
      );
}
