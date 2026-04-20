import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late bool _isFavorite;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // Sliver app bar with gradient
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppTheme.background,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.1), blurRadius: 8)
                  ],
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: AppTheme.textPrimary, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8)
                      ],
                    ),
                    child: Icon(
                      _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _isFavorite ? Colors.red : AppTheme.textSecondary,
                      size: 20,
                    ),
                  ),
                  onPressed: () {
                    setState(() => _isFavorite = !_isFavorite);
                    widget.onFavoriteToggle();
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _diffColor(recipe.difficulty).withOpacity(0.2),
                      _diffColor(recipe.difficulty).withOpacity(0.05),
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    recipe.emoji,
                    style: const TextStyle(fontSize: 100),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & tags
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: recipe.tags
                        .map((tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    recipe.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats row
                  _StatsRow(recipe: recipe),
                  const SizedBox(height: 28),

                  // Ingredients
                  _SectionTitle(title: '🛒 Ingrédients requis'),
                  const SizedBox(height: 12),
                  ...recipe.requiredIngredients.map(
                    (ing) => _IngredientRow(ingredient: ing, required: true),
                  ),
                  if (recipe.optionalIngredients.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _SectionTitle(title: '✨ Optionnels'),
                    const SizedBox(height: 12),
                    ...recipe.optionalIngredients.map(
                      (ing) =>
                          _IngredientRow(ingredient: ing, required: false),
                    ),
                  ],
                  const SizedBox(height: 28),

                  // Steps
                  _SectionTitle(title: '👨‍🍳 Étapes'),
                  const SizedBox(height: 16),
                  ...recipe.steps.asMap().entries.map((e) {
                    final idx = e.key;
                    final step = e.value;
                    final isActive = idx == _currentStep;
                    final isDone = idx < _currentStep;
                    return GestureDetector(
                      onTap: () => setState(() => _currentStep = idx),
                      child: _StepTile(
                        step: step,
                        isActive: isActive,
                        isDone: isDone,
                        isLast: idx == recipe.steps.length - 1,
                      ),
                    );
                  }),
                  const SizedBox(height: 40),

                  // Navigation buttons
                  if (recipe.steps.isNotEmpty) ...[
                    Row(
                      children: [
                        if (_currentStep > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  setState(() => _currentStep--),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: AppTheme.primary),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                              ),
                              child: const Text('← Précédent',
                                  style:
                                      TextStyle(color: AppTheme.primary)),
                            ),
                          ),
                        if (_currentStep > 0) const SizedBox(width: 12),
                        if (_currentStep < recipe.steps.length - 1)
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  setState(() => _currentStep++),
                              child: const Text('Suivant →'),
                            ),
                          )
                        else
                          Expanded(
                            child: ElevatedButton(
                              onPressed: null,
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryDark),
                              child: const Text('🎉 Bon appétit !',
                                  style:
                                      TextStyle(color: Colors.white)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _diffColor(String d) {
    switch (d) {
      case 'hard':
        return AppTheme.secondary;
      case 'medium':
        return AppTheme.accent;
      default:
        return AppTheme.primary;
    }
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final Recipe recipe;
  const _StatsRow({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('⏱️', 'Prépa', '${recipe.prepTimeMinutes} min'),
      ('🔥', 'Cuisson', '${recipe.cookTimeMinutes} min'),
      ('👥', 'Pers.', '${recipe.servings}'),
      if (recipe.calories > 0) ('💪', 'Kcal', '${recipe.calories}'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: stats.map((s) {
          return Column(
            children: [
              Text(s.$1, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 4),
              Text(s.$3,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      fontSize: 15)),
              Text(s.$2,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final dynamic ingredient;
  final bool required;
  const _IngredientRow({required this.ingredient, required this.required});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(ingredient.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Text(
            ingredient.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: required ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
          if (!required) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('optionnel',
                  style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final dynamic step;
  final bool isActive;
  final bool isDone;
  final bool isLast;

  const _StepTile({
    required this.step,
    required this.isActive,
    required this.isDone,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDone
                      ? AppTheme.primary
                      : isActive
                          ? AppTheme.primary
                          : AppTheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isActive || isDone
                        ? AppTheme.primary
                        : AppTheme.divider,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 18)
                      : Text(
                          '${step.stepNumber}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isActive
                                ? Colors.white
                                : AppTheme.textSecondary,
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDone
                        ? AppTheme.primary.withOpacity(0.4)
                        : AppTheme.divider,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primary.withOpacity(0.08)
                      : AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isActive
                        ? AppTheme.primary.withOpacity(0.3)
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.instruction,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: isActive
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        fontWeight: isActive
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                    ),
                    if (step.duration != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.timer_outlined,
                              size: 13,
                              color: isActive
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '${step.duration!.inMinutes} min',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
