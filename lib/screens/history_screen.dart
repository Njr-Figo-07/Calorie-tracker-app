import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/tracker_provider.dart';
import '../theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TrackerProvider>(
      builder: (context, provider, _) {
        final history = provider.history;

        return Scaffold(
          appBar: AppBar(
            title: const Text('History'),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: provider.loadHistory,
              ),
            ],
          ),
          body: history.isEmpty
              ? const _EmptyHistory()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    // Weekly summary (last 7 days)
                    if (history.length >= 2)
                      _WeeklySummaryCard(
                        history: history.take(7).toList(),
                        calorieGoal: provider.calorieGoal,
                      ),
                    if (history.length >= 2) const SizedBox(height: 16),

                    // Daily history list
                    ...history.map((day) => _DayCard(
                          dayData: day,
                          calorieGoal: provider.calorieGoal,
                          proteinGoal: provider.proteinGoal,
                        )),
                  ],
                ),
        );
      },
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bar_chart_rounded, size: 72, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'No history yet',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start logging meals to see your\ndaily intake history here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  final double calorieGoal;

  const _WeeklySummaryCard(
      {required this.history, required this.calorieGoal});

  @override
  Widget build(BuildContext context) {
    final avgCal = history.isEmpty
        ? 0.0
        : history.fold<double>(
                0, (s, d) => s + (d['total_calories'] as num).toDouble()) /
            history.length;
    final avgPro = history.isEmpty
        ? 0.0
        : history.fold<double>(
                0, (s, d) => s + (d['total_protein'] as num).toDouble()) /
            history.length;
    final daysLogged = history.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_rounded,
                    color: AppTheme.primary, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Recent Average',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const Spacer(),
                Text(
                  '$daysLogged day${daysLogged == 1 ? '' : 's'} logged',
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryChip(
                    label: 'Avg Calories',
                    value: '${avgCal.toInt()} kcal',
                    color: AppTheme.calorieColor,
                    icon: Icons.local_fire_department_rounded,
                    subText: avgCal > calorieGoal
                        ? '${(avgCal - calorieGoal).toInt()} over goal'
                        : '${(calorieGoal - avgCal).toInt()} under goal',
                    subColor: avgCal > calorieGoal
                        ? Colors.red
                        : AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryChip(
                    label: 'Avg Protein',
                    value: '${avgPro.toStringAsFixed(1)}g',
                    color: AppTheme.proteinColor,
                    icon: Icons.fitness_center,
                    subText: 'per day',
                    subColor: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final String subText;
  final Color subColor;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.subText,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 11, color: color, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color)),
          const SizedBox(height: 2),
          Text(subText,
              style:
                  TextStyle(fontSize: 11, color: subColor)),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final Map<String, dynamic> dayData;
  final double calorieGoal;
  final double proteinGoal;

  const _DayCard({
    required this.dayData,
    required this.calorieGoal,
    required this.proteinGoal,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = dayData['date'] as String;
    final calories = (dayData['total_calories'] as num).toDouble();
    final protein = (dayData['total_protein'] as num).toDouble();
    final entryCount = (dayData['entry_count'] as num).toInt();

    final calProgress = (calories / calorieGoal).clamp(0.0, 1.0);
    final proProgress = (protein / proteinGoal).clamp(0.0, 1.0);
    final isOver = calories > calorieGoal;

    final date = DateTime.tryParse(dateStr);
    final isToday = date != null &&
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    final isYesterday = date != null &&
        date.year == DateTime.now().subtract(const Duration(days: 1)).year &&
        date.month ==
            DateTime.now().subtract(const Duration(days: 1)).month &&
        date.day == DateTime.now().subtract(const Duration(days: 1)).day;

    final displayDate = isToday
        ? 'Today'
        : isYesterday
            ? 'Yesterday'
            : (date != null
                ? DateFormat('EEE, d MMM').format(date)
                : dateStr);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date row
              Row(
                children: [
                  Text(
                    displayDate,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isToday ? AppTheme.primary : AppTheme.textPrimary,
                    ),
                  ),
                  if (isToday)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    '$entryCount item${entryCount == 1 ? '' : 's'}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Calories bar
              _ProgressRow(
                icon: Icons.local_fire_department_rounded,
                iconColor: AppTheme.calorieColor,
                label:
                    '${calories.toInt()} / ${calorieGoal.toInt()} kcal',
                progress: calProgress,
                color: isOver ? Colors.redAccent : AppTheme.primary,
                trailText:
                    isOver ? '+${(calories - calorieGoal).toInt()}' : null,
                trailColor: Colors.redAccent,
              ),
              const SizedBox(height: 8),

              // Protein bar
              _ProgressRow(
                icon: Icons.fitness_center,
                iconColor: AppTheme.proteinColor,
                label:
                    '${protein.toStringAsFixed(1)} / ${proteinGoal.toInt()}g protein',
                progress: proProgress,
                color: AppTheme.proteinColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final double progress;
  final Color color;
  final String? trailText;
  final Color? trailColor;

  const _ProgressRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.progress,
    required this.color,
    this.trailText,
    this.trailColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
            const Spacer(),
            if (trailText != null)
              Text(
                trailText!,
                style: TextStyle(
                    fontSize: 12,
                    color: trailColor,
                    fontWeight: FontWeight.w600),
              ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
