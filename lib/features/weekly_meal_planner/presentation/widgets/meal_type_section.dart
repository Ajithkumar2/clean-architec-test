import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_type.dart';
import '../bloc/week_menu_bloc.dart';
import '../bloc/week_menu_event.dart';
import 'meal_card.dart';

class MealTypeSection extends StatelessWidget {
  final MealType mealType;
  final List<Meal> meals;
  final DateTime date;

  const MealTypeSection({
    super.key,
    required this.mealType,
    required this.meals,
    required this.date,
  });

  IconData get _icon {
    switch (mealType) {
      case MealType.breakfast:
        return Icons.wb_sunny_rounded;
      case MealType.lunch:
        return Icons.lunch_dining_rounded;
      case MealType.dinner:
        return Icons.dinner_dining_rounded;
      case MealType.snack:
        return Icons.cookie_outlined;
    }
  }

  Color _accentColor(ThemeData theme) {
    switch (mealType) {
      case MealType.breakfast:
        return Colors.amber.shade700;
      case MealType.lunch:
        return Colors.teal.shade700;
      case MealType.dinner:
        return Colors.indigo.shade700;
      case MealType.snack:
        return Colors.orange.shade700;
    }
  }

  Future<void> _addNewMeal(BuildContext context) async {
    final newMeal = await showDialog<Meal>(
      context: context,
      builder: (dialogContext) => _AddMealDialog(
        mealType: mealType,
        date: date,
      ),
    );

    if (newMeal != null && context.mounted) {
      context.read<WeekMenuBloc>().add(UpdateMealEvent(newMeal));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _accentColor(theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                mealType.displayName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${meals.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => _addNewMeal(context),
              ),
            ],
          ),
        ),
        // Meals List
        if (meals.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Card(
              color: theme.colorScheme.surfaceVariant.withOpacity(0.2),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withOpacity(0.4),
                  style: BorderStyle.solid,
                ),
              ),
              child: InkWell(
                onTap: () => _addNewMeal(context),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          _icon,
                          size: 26,
                          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.4),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'No ${mealType.displayName.toLowerCase()} planned',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          icon: const Icon(Icons.add, size: 16),
                          label: Text('Add ${mealType.displayName}'),
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                          onPressed: () => _addNewMeal(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: meals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealCard(
                key: ValueKey(meal.id),
                meal: meal,
              );
            },
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _AddMealDialog extends StatefulWidget {
  final MealType mealType;
  final DateTime date;

  const _AddMealDialog({
    required this.mealType,
    required this.date,
  });

  @override
  State<_AddMealDialog> createState() => _AddMealDialogState();
}

class _AddMealDialogState extends State<_AddMealDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final dateStr =
        '${widget.date.year.toString().padLeft(4, '0')}-${widget.date.month.toString().padLeft(2, '0')}-${widget.date.day.toString().padLeft(2, '0')}';
    final isSnack = widget.mealType == MealType.snack;

    final meal = Meal(
      id: '${dateStr}_${widget.mealType.name}_${DateTime.now().millisecondsSinceEpoch}',
      date: widget.date,
      type: widget.mealType,
      name: _nameController.text.trim(),
      referenceUrl: isSnack ? null : _urlController.text.trim(),
      notes: _notesController.text.trim(),
    );

    Navigator.of(context).pop(meal);
  }

  @override
  Widget build(BuildContext context) {
    final isSnack = widget.mealType == MealType.snack;

    return AlertDialog(
      title: Text('Add ${widget.mealType.displayName}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Meal Name',
                  hintText: 'e.g. Avocado Toast',
                  prefixIcon: const Icon(Icons.restaurant_menu_rounded, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  isDense: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Meal name cannot be empty';
                  }
                  return null;
                },
              ),
              if (!isSnack) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Reference URL',
                    hintText: 'https://...',
                    prefixIcon: const Icon(Icons.link_rounded, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    isDense: true,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Recipe steps, ingredient details, etc.',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 36),
                    child: Icon(Icons.notes_rounded, size: 20),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Save'),
          onPressed: _submit,
        ),
      ],
    );
  }
}
