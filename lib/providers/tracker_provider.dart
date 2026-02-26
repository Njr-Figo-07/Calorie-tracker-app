import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/meal.dart';
import '../models/log_entry.dart';
import '../database/db_helper.dart';

class TrackerProvider extends ChangeNotifier {
  List<Meal> _meals = [];
  List<LogEntry> _todayEntries = [];
  List<Map<String, dynamic>> _history = [];

  double _calorieGoal = 2000;
  double _proteinGoal = 150;
  bool _isLoading = true;

  // ── Getters ────────────────────────────────────────────────────────────────

  List<Meal> get meals => _meals;
  List<LogEntry> get todayEntries => _todayEntries;
  List<Map<String, dynamic>> get history => _history;
  double get calorieGoal => _calorieGoal;
  double get proteinGoal => _proteinGoal;
  bool get isLoading => _isLoading;

  String get todayDate => DateFormat('yyyy-MM-dd').format(DateTime.now());

  double get todayCalories =>
      _todayEntries.fold(0, (s, e) => s + e.totalCalories);
  double get todayProtein =>
      _todayEntries.fold(0, (s, e) => s + e.totalProtein);

  List<LogEntry> entriesByType(String type) =>
      _todayEntries.where((e) => e.mealType == type).toList();

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> init() async {
    await _loadGoals();
    await Future.wait([loadMeals(), loadTodayEntries(), loadHistory()]);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    _calorieGoal = prefs.getDouble('calorie_goal') ?? 2000;
    _proteinGoal = prefs.getDouble('protein_goal') ?? 150;
  }

  Future<void> saveGoals(double calories, double protein) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('calorie_goal', calories);
    await prefs.setDouble('protein_goal', protein);
    _calorieGoal = calories;
    _proteinGoal = protein;
    notifyListeners();
  }

  // ── Meals ──────────────────────────────────────────────────────────────────

  Future<void> loadMeals() async {
    _meals = await DbHelper.instance.getAllMeals();
    notifyListeners();
  }

  Future<List<Meal>> searchMeals(String query) async {
    if (query.trim().isEmpty) return _meals;
    return DbHelper.instance.searchMeals(query.trim());
  }

  Future<void> addMeal(Meal meal) async {
    await DbHelper.instance.insertMeal(meal);
    await loadMeals();
  }

  Future<void> updateMeal(Meal meal) async {
    await DbHelper.instance.updateMeal(meal);
    await loadMeals();
  }

  Future<void> deleteMeal(int id) async {
    await DbHelper.instance.deleteMeal(id);
    await loadMeals();
  }

  // ── Log Entries ────────────────────────────────────────────────────────────

  Future<void> loadTodayEntries() async {
    _todayEntries = await DbHelper.instance.getEntriesForDate(todayDate);
    notifyListeners();
  }

  Future<void> loadHistory() async {
    _history = await DbHelper.instance.getDailyTotals(30);
    notifyListeners();
  }

  Future<void> logMeal({
    required Meal meal,
    required String mealType,
    required double servings,
  }) async {
    final entry = LogEntry(
      mealId: meal.id!,
      mealName: meal.name,
      caloriesPerServing: meal.calories,
      proteinPerServing: meal.protein,
      date: todayDate,
      mealType: mealType,
      servings: servings,
    );
    await DbHelper.instance.insertLogEntry(entry);
    await loadTodayEntries();
    await loadHistory();
  }

  Future<void> deleteLogEntry(int id) async {
    await DbHelper.instance.deleteLogEntry(id);
    await loadTodayEntries();
    await loadHistory();
  }
}
