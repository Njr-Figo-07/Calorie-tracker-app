import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/meal.dart';
import '../models/log_entry.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _db;

  DbHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('calorie_tracker.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE meals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        serving_unit TEXT NOT NULL DEFAULT 'serving'
      )
    ''');
    await db.execute('''
      CREATE TABLE log_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        meal_id INTEGER NOT NULL,
        meal_name TEXT NOT NULL,
        calories_per_serving REAL NOT NULL,
        protein_per_serving REAL NOT NULL,
        date TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        servings REAL NOT NULL
      )
    ''');
  }

  // ── Meals ──────────────────────────────────────────────────────────────────

  Future<Meal> insertMeal(Meal meal) async {
    final db = await database;
    final id = await db.insert('meals', meal.toMap());
    return meal.copyWith(id: id);
  }

  Future<List<Meal>> getAllMeals() async {
    final db = await database;
    final rows = await db.query('meals', orderBy: 'name ASC');
    return rows.map(Meal.fromMap).toList();
  }

  Future<List<Meal>> searchMeals(String query) async {
    final db = await database;
    final rows = await db.query(
      'meals',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
    return rows.map(Meal.fromMap).toList();
  }

  Future<void> updateMeal(Meal meal) async {
    final db = await database;
    await db.update('meals', meal.toMap(), where: 'id = ?', whereArgs: [meal.id]);
  }

  Future<void> deleteMeal(int id) async {
    final db = await database;
    await db.delete('meals', where: 'id = ?', whereArgs: [id]);
  }

  // ── Log Entries ────────────────────────────────────────────────────────────

  Future<LogEntry> insertLogEntry(LogEntry entry) async {
    final db = await database;
    final id = await db.insert('log_entries', entry.toMap());
    return LogEntry(
      id: id,
      mealId: entry.mealId,
      mealName: entry.mealName,
      caloriesPerServing: entry.caloriesPerServing,
      proteinPerServing: entry.proteinPerServing,
      date: entry.date,
      mealType: entry.mealType,
      servings: entry.servings,
    );
  }

  Future<List<LogEntry>> getEntriesForDate(String date) async {
    final db = await database;
    final rows = await db.query(
      'log_entries',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'meal_type ASC, id ASC',
    );
    return rows.map(LogEntry.fromMap).toList();
  }

  Future<void> deleteLogEntry(int id) async {
    final db = await database;
    await db.delete('log_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getDailyTotals(int days) async {
    final db = await database;
    return db.rawQuery('''
      SELECT
        date,
        ROUND(SUM(calories_per_serving * servings)) AS total_calories,
        ROUND(SUM(protein_per_serving  * servings), 1) AS total_protein,
        COUNT(*) AS entry_count
      FROM log_entries
      GROUP BY date
      ORDER BY date DESC
      LIMIT ?
    ''', [days]);
  }
}
