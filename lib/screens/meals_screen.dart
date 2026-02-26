import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import '../models/meal.dart';
import '../theme.dart';
import 'add_edit_meal_screen.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _searchCtrl = TextEditingController();
  List<Meal>? _filtered;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String query, List<Meal> allMeals) {
    if (query.trim().isEmpty) {
      setState(() => _filtered = null);
    } else {
      final q = query.toLowerCase();
      setState(() => _filtered =
          allMeals.where((m) => m.name.toLowerCase().contains(q)).toList());
    }
  }

  Future<void> _deleteMeal(
      BuildContext context, TrackerProvider provider, Meal meal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete Meal'),
        content: Text(
            'Delete "${meal.name}"? This won\'t remove past log entries.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.deleteMeal(meal.id!);
      if (context.mounted) {
        setState(() => _filtered = null);
        _searchCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${meal.name}" deleted'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TrackerProvider>(
      builder: (context, provider, _) {
        final meals = _filtered ?? provider.meals;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Meals'),
            actions: [
              IconButton(
                tooltip: 'Create meal',
                icon: const Icon(Icons.add_rounded),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddEditMealScreen()),
                  );
                  if (mounted) setState(() => _filtered = null);
                  _searchCtrl.clear();
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Search bar
              Container(
                color: AppTheme.primary,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (q) => _onSearch(q, provider.meals),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search meals…',
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon:
                        const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: Colors.white70),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _filtered = null);
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Colors.white54, width: 1.5),
                    ),
                  ),
                ),
              ),

              // Count bar
              if (provider.meals.isNotEmpty)
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  child: Text(
                    _filtered != null
                        ? '${_filtered!.length} of ${provider.meals.length} meals'
                        : '${provider.meals.length} meal${provider.meals.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ),

              // List
              Expanded(
                child: meals.isEmpty
                    ? _buildEmpty(context, provider.meals.isEmpty)
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: meals.length,
                        separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            indent: 72,
                            color: AppTheme.dividerColor),
                        itemBuilder: (ctx, i) {
                          final meal = meals[i];
                          return _MealTile(
                            meal: meal,
                            onEdit: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddEditMealScreen(meal: meal),
                                ),
                              );
                              if (mounted) setState(() => _filtered = null);
                            },
                            onDelete: () =>
                                _deleteMeal(context, provider, meal),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AddEditMealScreen()),
              );
              if (mounted) setState(() => _filtered = null);
              _searchCtrl.clear();
            },
            icon: const Icon(Icons.add),
            label: const Text('New Meal'),
          ),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, bool noMeals) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              noMeals
                  ? Icons.restaurant_menu_outlined
                  : Icons.search_off_rounded,
              size: 72,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              noMeals ? 'No meals created yet' : 'No results found',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            if (noMeals)
              const Text(
                'Create meals once and reuse them every day when logging.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary),
              ),
            if (noMeals) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AddEditMealScreen()),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Create First Meal'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  final Meal meal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MealTile({
    required this.meal,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('meal_${meal.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red.shade400,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false; // let onDelete handle it
      },
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: AppTheme.primary.withOpacity(0.12),
          child: Text(
            meal.name.isNotEmpty ? meal.name[0].toUpperCase() : '?',
            style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 16),
          ),
        ),
        title: Text(meal.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Row(
          children: [
            const Icon(Icons.local_fire_department_rounded,
                size: 13, color: AppTheme.calorieColor),
            const SizedBox(width: 3),
            Text(
              '${meal.calories.toInt()} kcal',
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.calorieColor),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.fitness_center,
                size: 13, color: AppTheme.proteinColor),
            const SizedBox(width: 3),
            Text(
              '${meal.protein.toStringAsFixed(1)}g protein',
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.proteinColor),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'per ${meal.servingUnit}',
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  size: 20, color: AppTheme.textSecondary),
              onPressed: onEdit,
              tooltip: 'Edit',
            ),
          ],
        ),
      ),
    );
  }
}
