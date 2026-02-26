class LogEntry {
  final int? id;
  final int mealId;
  final String mealName;
  final double caloriesPerServing;
  final double proteinPerServing;
  final String date;
  final String mealType;
  final double servings;

  const LogEntry({
    this.id,
    required this.mealId,
    required this.mealName,
    required this.caloriesPerServing,
    required this.proteinPerServing,
    required this.date,
    required this.mealType,
    required this.servings,
  });

  double get totalCalories => caloriesPerServing * servings;
  double get totalProtein => proteinPerServing * servings;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'meal_id': mealId,
        'meal_name': mealName,
        'calories_per_serving': caloriesPerServing,
        'protein_per_serving': proteinPerServing,
        'date': date,
        'meal_type': mealType,
        'servings': servings,
      };

  factory LogEntry.fromMap(Map<String, dynamic> map) => LogEntry(
        id: map['id'] as int?,
        mealId: map['meal_id'] as int,
        mealName: map['meal_name'] as String,
        caloriesPerServing: (map['calories_per_serving'] as num).toDouble(),
        proteinPerServing: (map['protein_per_serving'] as num).toDouble(),
        date: map['date'] as String,
        mealType: map['meal_type'] as String,
        servings: (map['servings'] as num).toDouble(),
      );
}
