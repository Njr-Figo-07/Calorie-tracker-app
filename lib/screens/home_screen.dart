import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/tracker_provider.dart';
import '../models/log_entry.dart';
import '../theme.dart';
import 'log_meal_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TrackerProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'FitTrack',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  DateFormat('EEEE, d MMM yyyy').format(DateTime.now()),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Daily Goals',
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => _showGoalsDialog(context, provider),
              ),
            ],
          ),
          body: RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: provider.loadTodayEntries,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _DailySummaryCard(provider: provider),
                const SizedBox(height: 16),
                _MealSection(
                  title: 'Breakfast',
                  icon: Icons.wb_sunny_rounded,
                  iconColor: const Color(0xFFFB8C00),
                  mealType: 'breakfast',
                  entries: provider.entriesByType('breakfast'),
                  onAdd: () => _openLog(context, 'breakfast'),
                  onDelete: provider.deleteLogEntry,
                ),
                const SizedBox(height: 10),
                _MealSection(
                  title: 'Lunch',
                  icon: Icons.lunch_dining_rounded,
                  iconColor: const Color(0xFF00897B),
                  mealType: 'lunch',
                  entries: provider.entriesByType('lunch'),
                  onAdd: () => _openLog(context, 'lunch'),
                  onDelete: provider.deleteLogEntry,
                ),
                const SizedBox(height: 10),
                _MealSection(
                  title: 'Dinner',
                  icon: Icons.dinner_dining_rounded,
                  iconColor: const Color(0xFF5E35B1),
                  mealType: 'dinner',
                  entries: provider.entriesByType('dinner'),
                  onAdd: () => _openLog(context, 'dinner'),
                  onDelete: provider.deleteLogEntry,
                ),
                const SizedBox(height: 10),
                _MealSection(
                  title: 'Snacks',
                  icon: Icons.cookie_rounded,
                  iconColor: const Color(0xFFE53935),
                  mealType: 'snacks',
                  entries: provider.entriesByType('snacks'),
                  onAdd: () => _openLog(context, 'snacks'),
                  onDelete: provider.deleteLogEntry,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openLog(BuildContext context, String mealType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LogMealScreen(defaultMealType: mealType),
      ),
    );
  }

  void _showGoalsDialog(BuildContext context, TrackerProvider provider) {
    final calCtrl =
        TextEditingController(text: provider.calorieGoal.toInt().toString());
    final proCtrl =
        TextEditingController(text: provider.proteinGoal.toInt().toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.tune_rounded, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Daily Goals'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: calCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calorie Goal',
                suffixText: 'kcal',
                prefixIcon: Icon(Icons.local_fire_department_rounded,
                    color: AppTheme.calorieColor),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: proCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Protein Goal',
                suffixText: 'g',
                prefixIcon:
                    Icon(Icons.fitness_center, color: AppTheme.proteinColor),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final cal =
                  double.tryParse(calCtrl.text) ?? provider.calorieGoal;
              final pro =
                  double.tryParse(proCtrl.text) ?? provider.proteinGoal;
              provider.saveGoals(cal, pro);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ── Daily Summary Card ────────────────────────────────────────────────────────

class _DailySummaryCard extends StatelessWidget {
  final TrackerProvider provider;
  const _DailySummaryCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final remaining = (provider.calorieGoal - provider.todayCalories).round();
    final calorieProgress =
        (provider.todayCalories / provider.calorieGoal).clamp(0.0, 1.0);
    final proteinProgress =
        (provider.todayProtein / provider.proteinGoal).clamp(0.0, 1.0);
    final isOverGoal = provider.todayCalories > provider.calorieGoal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Calorie ring row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _StatColumn(
                  label: 'Eaten',
                  value: provider.todayCalories.toInt().toString(),
                  unit: 'kcal',
                  color: AppTheme.calorieColor,
                ),
                _CalorieRing(
                  progress: calorieProgress,
                  remaining: remaining,
                  isOver: isOverGoal,
                ),
                _StatColumn(
                  label: 'Goal',
                  value: provider.calorieGoal.toInt().toString(),
                  unit: 'kcal',
                  color: AppTheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Protein row
            Row(
              children: [
                const Icon(Icons.fitness_center,
                    size: 15, color: AppTheme.proteinColor),
                const SizedBox(width: 6),
                const Text(
                  'Protein',
                  style: TextStyle(
                      color: AppTheme.proteinColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
                const Spacer(),
                Text(
                  '${provider.todayProtein.toStringAsFixed(1)} / ${provider.proteinGoal.toInt()} g',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: proteinProgress,
                minHeight: 9,
                backgroundColor: Colors.grey[200],
                valueColor:
                    const AlwaysStoppedAnimation(AppTheme.proteinColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.1)),
        Text(unit,
            style:
                const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
      ],
    );
  }
}

class _CalorieRing extends StatelessWidget {
  final double progress;
  final int remaining;
  final bool isOver;

  const _CalorieRing(
      {required this.progress,
      required this.remaining,
      required this.isOver});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(120, 120),
            painter: _RingPainter(progress: progress, isOver: isOver),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                remaining.abs().toString(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: isOver ? Colors.redAccent : AppTheme.textPrimary,
                  height: 1.0,
                ),
              ),
              Text(
                isOver ? 'over' : 'left',
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary),
              ),
              const Text(
                'kcal',
                style:
                    TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final bool isOver;

  _RingPainter({required this.progress, required this.isOver});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFEEEEEE)
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    // Progress arc
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      Paint()
        ..color = isOver ? Colors.redAccent : AppTheme.primary
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.isOver != isOver;
}

// ── Meal Section ──────────────────────────────────────────────────────────────

class _MealSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final String mealType;
  final List<LogEntry> entries;
  final VoidCallback onAdd;
  final Function(int) onDelete;

  const _MealSection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.mealType,
    required this.entries,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  State<_MealSection> createState() => _MealSectionState();
}

class _MealSectionState extends State<_MealSection> {
  bool _expanded = true;

  double get _totalCalories =>
      widget.entries.fold(0.0, (s, e) => s + e.totalCalories);
  double get _totalProtein =>
      widget.entries.fold(0.0, (s, e) => s + e.totalProtein);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.iconColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        Icon(widget.icon, color: widget.iconColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const Spacer(),
                  if (widget.entries.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.calorieColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${_totalCalories.toInt()} kcal',
                        style: const TextStyle(
                          color: AppTheme.calorieColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          if (_expanded) ...[
            if (widget.entries.isNotEmpty) ...[
              const Divider(height: 1, color: AppTheme.dividerColor),
              ...widget.entries.map((e) => _EntryTile(
                    entry: e,
                    onDelete: () => widget.onDelete(e.id!),
                  )),
              Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 8, top: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(Icons.fitness_center,
                        size: 13, color: AppTheme.proteinColor),
                    const SizedBox(width: 4),
                    Text(
                      '${_totalProtein.toStringAsFixed(1)}g protein',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.proteinColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // Add food button
            InkWell(
              onTap: widget.onAdd,
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(14)),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.entries.isEmpty
                      ? Colors.transparent
                      : const Color(0xFFF9F9F9),
                  borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(14)),
                  border: widget.entries.isEmpty
                      ? null
                      : const Border(
                          top: BorderSide(
                              color: AppTheme.dividerColor)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.add,
                          color: AppTheme.primary, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Add food',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final LogEntry entry;
  final VoidCallback onDelete;

  const _EntryTile({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('log_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red.shade400,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.mealName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_fmtServings(entry.servings)} · ${entry.totalProtein.toStringAsFixed(1)}g protein',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Text(
              '${entry.totalCalories.toInt()} kcal',
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtServings(double s) {
    final str = s == s.truncateToDouble() ? s.toInt().toString() : s.toString();
    return '$str serving${s == 1 ? '' : 's'}';
  }
}
