import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import '../models/meal.dart';
import '../theme.dart';

class AddEditMealScreen extends StatefulWidget {
  final Meal? meal; // null = create, non-null = edit

  const AddEditMealScreen({super.key, this.meal});

  @override
  State<AddEditMealScreen> createState() => _AddEditMealScreenState();
}

class _AddEditMealScreenState extends State<AddEditMealScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _caloriesCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _unitCtrl;
  bool _saving = false;

  bool get _isEditing => widget.meal != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.meal?.name ?? '');
    _caloriesCtrl = TextEditingController(
        text: widget.meal != null
            ? widget.meal!.calories.toInt().toString()
            : '');
    _proteinCtrl = TextEditingController(
        text: widget.meal != null
            ? widget.meal!.protein.toStringAsFixed(1)
            : '');
    _unitCtrl = TextEditingController(
        text: widget.meal?.servingUnit ?? 'serving');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = context.read<TrackerProvider>();
    final meal = Meal(
      id: widget.meal?.id,
      name: _nameCtrl.text.trim(),
      calories: double.parse(_caloriesCtrl.text),
      protein: double.parse(_proteinCtrl.text),
      servingUnit: _unitCtrl.text.trim().isEmpty
          ? 'serving'
          : _unitCtrl.text.trim(),
    );

    if (_isEditing) {
      await provider.updateMeal(meal);
    } else {
      await provider.addMeal(meal);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Meal' : 'Create Meal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppTheme.primary.withOpacity(0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: AppTheme.primary, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Enter values per one serving. You can specify multiple servings when logging.',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.primaryDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Meal name
              _FieldLabel(label: 'Meal Name'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g. Chicken Breast, Oats & Milk…',
                  prefixIcon: Icon(Icons.restaurant_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Please enter a name' : null,
              ),
              const SizedBox(height: 18),

              // Calories
              _FieldLabel(label: 'Calories per Serving'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _caloriesCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: false),
                decoration: const InputDecoration(
                  hintText: '0',
                  suffixText: 'kcal',
                  prefixIcon: Icon(
                    Icons.local_fire_department_rounded,
                    color: AppTheme.calorieColor,
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter calories';
                  }
                  final n = double.tryParse(v);
                  if (n == null || n < 0) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Protein
              _FieldLabel(label: 'Protein per Serving'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _proteinCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: '0',
                  suffixText: 'g',
                  prefixIcon: Icon(
                    Icons.fitness_center,
                    color: AppTheme.proteinColor,
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter protein';
                  }
                  final n = double.tryParse(v);
                  if (n == null || n < 0) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Serving unit
              _FieldLabel(label: 'Serving Unit (optional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _unitCtrl,
                textCapitalization: TextCapitalization.none,
                decoration: const InputDecoration(
                  hintText: 'e.g. serving, 100g, 1 cup, slice…',
                  prefixIcon: Icon(Icons.straighten_outlined),
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Create Meal',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: AppTheme.textPrimary),
    );
  }
}
