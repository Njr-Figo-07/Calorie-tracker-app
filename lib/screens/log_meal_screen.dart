import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import '../models/meal.dart';
import '../theme.dart';
import 'add_edit_meal_screen.dart';

class LogMealScreen extends StatefulWidget {
  final String defaultMealType;

  const LogMealScreen({super.key, required this.defaultMealType});

  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  final _searchCtrl = TextEditingController();
  List<Meal> _displayedMeals = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _displayedMeals =
          context.read<TrackerProvider>().meals;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String query, TrackerProvider provider) async {
    setState(() => _searching = true);
    final results = await provider.searchMeals(query);
    if (mounted) {
      setState(() {
        _displayedMeals = results;
        _searching = false;
      });
    }
  }

  void _onMealTap(BuildContext context, Meal meal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _LogMealSheet(
        meal: meal,
        defaultMealType: widget.defaultMealType,
        onLog: (mealType, servings) async {
          final provider = context.read<TrackerProvider>();
          await provider.logMeal(
            meal: meal,
            mealType: mealType,
            servings: servings,
          );
          if (context.mounted) {
            Navigator.pop(context); // close sheet
            Navigator.pop(context); // go back to home
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${meal.name} added to log'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppTheme.primary,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TrackerProvider>();

    // Sync on first build when meals load
    if (_displayedMeals.isEmpty &&
        provider.meals.isNotEmpty &&
        _searchCtrl.text.isEmpty) {
      _displayedMeals = provider.meals;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Add Food'),
        actions: [
          IconButton(
            tooltip: 'Create new meal',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                    builder: (_) => const AddEditMealScreen()),
              );
              if (result == true && mounted) {
                final updated = await provider.searchMeals('');
                setState(() => _displayedMeals = updated);
              }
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
              onChanged: (q) => _onSearch(q, provider),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search your meals…',
                hintStyle: const TextStyle(color: Colors.white70),
                prefixIcon:
                    const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _displayedMeals = provider.meals);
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
                  borderSide:
                      const BorderSide(color: Colors.white54, width: 1.5),
                ),
              ),
            ),
          ),

          // List
          Expanded(
            child: _searching
                ? const Center(child: CircularProgressIndicator())
                : _displayedMeals.isEmpty
                    ? _EmptyState(
                        isSearch: _searchCtrl.text.isNotEmpty,
                        onCreate: () async {
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AddEditMealScreen()),
                          );
                          if (result == true && mounted) {
                            final updated =
                                await provider.searchMeals('');
                            setState(
                                () => _displayedMeals = updated);
                          }
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8),
                        itemCount: _displayedMeals.length,
                        separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            indent: 68,
                            color: AppTheme.dividerColor),
                        itemBuilder: (ctx, i) {
                          final meal = _displayedMeals[i];
                          return _MealListTile(
                            meal: meal,
                            onTap: () => _onMealTap(context, meal),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _MealListTile extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  const _MealListTile({required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: AppTheme.primary.withOpacity(0.12),
        child: Text(
          meal.name.isNotEmpty ? meal.name[0].toUpperCase() : '?',
          style: const TextStyle(
              color: AppTheme.primary, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(meal.name,
          style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        '${meal.protein.toStringAsFixed(1)}g protein · per ${meal.servingUnit}',
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${meal.calories.toInt()}',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppTheme.calorieColor),
          ),
          const Text('kcal',
              style:
                  TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isSearch;
  final VoidCallback onCreate;

  const _EmptyState({required this.isSearch, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearch
                  ? Icons.search_off_rounded
                  : Icons.restaurant_menu_outlined,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              isSearch ? 'No meals match your search' : 'No meals yet',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            if (!isSearch)
              const Text(
                'Create your first meal to start tracking',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary),
              ),
            const SizedBox(height: 24),
            if (!isSearch)
              ElevatedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Create Meal'),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom Sheet ──────────────────────────────────────────────────────────────

class _LogMealSheet extends StatefulWidget {
  final Meal meal;
  final String defaultMealType;
  final Future<void> Function(String mealType, double servings) onLog;

  const _LogMealSheet({
    required this.meal,
    required this.defaultMealType,
    required this.onLog,
  });

  @override
  State<_LogMealSheet> createState() => _LogMealSheetState();
}

class _LogMealSheetState extends State<_LogMealSheet> {
  final _servingsCtrl = TextEditingController(text: '1');
  late String _selectedMealType;
  bool _loading = false;

  final _mealTypes = const [
    ('breakfast', 'Breakfast'),
    ('lunch', 'Lunch'),
    ('dinner', 'Dinner'),
    ('snacks', 'Snacks'),
  ];

  double get _servings =>
      double.tryParse(_servingsCtrl.text) ?? 1.0;
  double get _previewCalories => widget.meal.calories * _servings;
  double get _previewProtein => widget.meal.protein * _servings;

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.defaultMealType;
    _servingsCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _servingsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Meal name
            Text(
              widget.meal.name,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Per ${widget.meal.servingUnit}: ${widget.meal.calories.toInt()} kcal · ${widget.meal.protein.toStringAsFixed(1)}g protein',
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),

            // Servings input
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Servings',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _servingsCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          hintText: '1',
                          suffixText: 'serving(s)',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Preview totals
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _PreviewStat(
                          icon: Icons.local_fire_department_rounded,
                          color: AppTheme.calorieColor,
                          value:
                              '${_previewCalories.toInt()} kcal',
                        ),
                        const SizedBox(height: 6),
                        _PreviewStat(
                          icon: Icons.fitness_center,
                          color: AppTheme.proteinColor,
                          value:
                              '${_previewProtein.toStringAsFixed(1)}g',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Meal type
            const Text('Meal Type',
                style: TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _mealTypes.map((mt) {
                final selected = _selectedMealType == mt.$1;
                return ChoiceChip(
                  label: Text(mt.$2),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _selectedMealType = mt.$1),
                  selectedColor: AppTheme.primary.withOpacity(0.15),
                  labelStyle: TextStyle(
                    color:
                        selected ? AppTheme.primary : AppTheme.textSecondary,
                    fontWeight: selected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: selected
                        ? AppTheme.primary
                        : Colors.grey.shade300,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Log button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading || _servings <= 0
                    ? null
                    : () async {
                        setState(() => _loading = true);
                        await widget.onLog(_selectedMealType, _servings);
                      },
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Add to Log',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;

  const _PreviewStat(
      {required this.icon, required this.color, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(value,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
      ],
    );
  }
}
