import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../locator.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/suggested_meal.dart';
import '../bloc/meal_library_bloc.dart';
import '../bloc/meal_library_event.dart';
import '../bloc/meal_library_state.dart';
import '../bloc/week_menu_bloc.dart';
import '../bloc/week_menu_event.dart';

@RoutePage()
class MealLibraryPage extends StatelessWidget {
  const MealLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider<MealLibraryBloc>(
      create: (_) => locator<MealLibraryBloc>()
        ..add(const LoadYourMeals())
        ..add(const LoadSuggestedMeals()),
      child: MultiBlocListener(
        listeners: [
          BlocListener<MealLibraryBloc, MealLibraryState>(
            listenWhen: (previous, current) =>
                previous.addActionCounter != current.addActionCounter,
            listener: (context, state) {
              if (state.addSuccessMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.addSuccessMessage!),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                final weekStart =
                    context.read<WeekMenuBloc>().state.currentWeekStart;
                context
                    .read<WeekMenuBloc>()
                    .add(LoadWeekMenuEvent(weekStart: weekStart));
              } else if (state.addErrorMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.addErrorMessage!),
                      backgroundColor: theme.colorScheme.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              }
            },
          ),
          BlocListener<MealLibraryBloc, MealLibraryState>(
            listenWhen: (previous, current) =>
                previous.deleteActionCounter != current.deleteActionCounter,
            listener: (context, state) {
              final deletedMeal = state.lastDeletedMeal;
              if (deletedMeal != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('Deleted "${deletedMeal.name}"'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                final normalized = DateTime(
                  deletedMeal.date.year,
                  deletedMeal.date.month,
                  deletedMeal.date.day,
                );
                final monday = normalized.subtract(
                  Duration(days: normalized.weekday - DateTime.monday),
                );
                context
                    .read<WeekMenuBloc>()
                    .add(LoadWeekMenuEvent(weekStart: monday));
              }
            },
          ),
        ],
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Meal Library'),
              elevation: 0,
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Your meals'),
                  Tab(text: 'Suggested'),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                _YourMealsTab(),
                _SuggestedMealsTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MealTypeFilterBar extends StatelessWidget {
  final MealType? selectedFilter;
  final ValueChanged<MealType?> onSelected;

  const _MealTypeFilterBar({
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selectedFilter == null,
            onSelected: (_) => onSelected(null),
          ),
          const SizedBox(width: 8),
          ...MealType.values.map(
            (type) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(type.displayName),
                selected: selectedFilter == type,
                onSelected: (_) => onSelected(type),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _YourMealsTab extends StatelessWidget {
  const _YourMealsTab();

  Future<void> _confirmDelete(BuildContext context, Meal meal) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Meal'),
        content: Text(
          'Are you sure you want to delete "${meal.name.isNotEmpty ? meal.name : meal.type.displayName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<MealLibraryBloc>().add(DeleteUserMealRequested(meal));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealLibraryBloc, MealLibraryState>(
      buildWhen: (previous, current) =>
          previous.yourMealsStatus != current.yourMealsStatus ||
          previous.yourMeals != current.yourMeals ||
          previous.yourMealsError != current.yourMealsError ||
          previous.yourMealsFilter != current.yourMealsFilter,
      builder: (context, state) {
        return Column(
          children: [
            _MealTypeFilterBar(
              selectedFilter: state.yourMealsFilter,
              onSelected: (type) => context
                  .read<MealLibraryBloc>()
                  .add(YourMealsFilterChanged(type)),
            ),
            Expanded(
              child: _buildBody(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MealLibraryState state) {
    if (state.yourMealsStatus == MealLibraryTabStatus.loading &&
        state.yourMeals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.yourMealsStatus == MealLibraryTabStatus.error &&
        state.yourMeals.isEmpty) {
      return _ErrorView(
        message: state.yourMealsError ?? 'Failed to load your meals.',
        onRetry: () =>
            context.read<MealLibraryBloc>().add(const LoadYourMeals()),
      );
    }

    final filtered = state.filteredYourMeals;
    if (filtered.isEmpty) {
      return _EmptyView(
        icon: Icons.no_meals_rounded,
        title: state.yourMealsFilter == null
            ? 'No meals saved yet'
            : 'No ${state.yourMealsFilter!.displayName.toLowerCase()} meals',
        subtitle: state.yourMealsFilter == null
            ? 'Meals you add to your weekly plan will appear here.'
            : 'Try selecting a different meal type filter.',
      );
    }

    final grouped = _groupMealsByDate(filtered);

    return RefreshIndicator(
      onRefresh: () async {
        context.read<MealLibraryBloc>().add(const LoadYourMeals());
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: grouped.length,
        itemBuilder: (context, index) {
          final entry = grouped[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 12, bottom: 8),
                child: Text(
                  _formatDateHeader(entry.key),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
              ...entry.value.map(
                (meal) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LibraryMealCard(
                    name: meal.name,
                    mealType: meal.type,
                    notes: meal.notes,
                    referenceUrl: meal.type == MealType.snack
                        ? null
                        : meal.referenceUrl,
                    onDelete: () => _confirmDelete(context, meal),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<MapEntry<DateTime, List<Meal>>> _groupMealsByDate(List<Meal> meals) {
    final map = <DateTime, List<Meal>>{};
    for (final meal in meals) {
      final key = DateTime(meal.date.year, meal.date.month, meal.date.day);
      map.putIfAbsent(key, () => []).add(meal);
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return entries;
  }

  String _formatDateHeader(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday, $month ${date.day}, ${date.year}';
  }
}

class _SuggestedMealsTab extends StatelessWidget {
  const _SuggestedMealsTab();

  Future<void> _pickDateAndAdd(
    BuildContext context,
    SuggestedMeal meal,
  ) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate != null && context.mounted) {
      context.read<MealLibraryBloc>().add(
            AddSuggestedToPlanRequested(
              suggestedMeal: meal,
              date: pickedDate,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealLibraryBloc, MealLibraryState>(
      buildWhen: (previous, current) =>
          previous.suggestedMealsStatus != current.suggestedMealsStatus ||
          previous.suggestedMeals != current.suggestedMeals ||
          previous.suggestedMealsError != current.suggestedMealsError ||
          previous.filter != current.filter ||
          previous.isAddingToPlan != current.isAddingToPlan,
      builder: (context, state) {
        return Column(
          children: [
            _MealTypeFilterBar(
              selectedFilter: state.filter,
              onSelected: (type) => context
                  .read<MealLibraryBloc>()
                  .add(SuggestedFilterChanged(type)),
            ),
            Expanded(
              child: _buildBody(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MealLibraryState state) {
    if (state.suggestedMealsStatus == MealLibraryTabStatus.loading &&
        state.suggestedMeals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.suggestedMealsStatus == MealLibraryTabStatus.error &&
        state.suggestedMeals.isEmpty) {
      return _ErrorView(
        message:
            state.suggestedMealsError ?? 'Failed to load suggested meals.',
        onRetry: () =>
            context.read<MealLibraryBloc>().add(const LoadSuggestedMeals()),
      );
    }

    final filtered = state.filteredSuggestedMeals;
    if (filtered.isEmpty) {
      return _EmptyView(
        icon: Icons.restaurant_menu_rounded,
        title: 'No suggested meals',
        subtitle: state.filter == null
            ? 'Check back later for meal suggestions.'
            : 'No ${state.filter!.displayName.toLowerCase()} suggestions available.',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<MealLibraryBloc>().add(const LoadSuggestedMeals());
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final meal = filtered[index];
          return _LibraryMealCard(
            name: meal.name,
            mealType: meal.mealType,
            notes: meal.notes,
            referenceUrl:
                meal.mealType == MealType.snack ? null : meal.referenceUrl,
            trailingAction: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add to my plan'),
                onPressed: state.isAddingToPlan
                    ? null
                    : () => _pickDateAndAdd(context, meal),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LibraryMealCard extends StatelessWidget {
  final String name;
  final MealType mealType;
  final String notes;
  final String? referenceUrl;
  final Widget? trailingAction;
  final VoidCallback? onDelete;

  const _LibraryMealCard({
    required this.name,
    required this.mealType,
    required this.notes,
    this.referenceUrl,
    this.trailingAction,
    this.onDelete,
  });

  Future<void> _launchReferenceUrl(BuildContext context, String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;

    final uri = Uri.tryParse(
      trimmed.startsWith('http://') || trimmed.startsWith('https://')
          ? trimmed
          : 'https://$trimmed',
    );

    if (uri != null) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open link: $url')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error opening link: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasUrl =
        mealType != MealType.snack && (referenceUrl?.trim().isNotEmpty ?? false);
    final hasNotes = notes.trim().isNotEmpty;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    name.isNotEmpty ? name : 'Unnamed Meal',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(mealType.displayName),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                if (onDelete != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: theme.colorScheme.error,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Delete meal',
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),
            if (hasUrl) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _launchReferenceUrl(context, referenceUrl!),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          referenceUrl!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (hasNotes) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  notes,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ),
            ],
            if (trailingAction != null) ...[
              const SizedBox(height: 12),
              trailingAction!,
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
