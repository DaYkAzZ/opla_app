import 'ingredient.dart';

class RecipeStep {
  final int stepNumber;
  final String instruction;
  final Duration? duration;

  const RecipeStep({
    required this.stepNumber,
    required this.instruction,
    this.duration,
  });

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      stepNumber: json['step'] as int? ?? 0,
      instruction: json['instruction'] as String,
      duration: json['duration_minutes'] != null
          ? Duration(minutes: json['duration_minutes'] as int)
          : null,
    );
  }
}

class Recipe {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final List<Ingredient> requiredIngredients;
  final List<Ingredient> optionalIngredients;
  final List<RecipeStep> steps;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty; // easy / medium / hard
  final List<String> tags;
  final int calories;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.requiredIngredients,
    this.optionalIngredients = const [],
    required this.steps,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    this.tags = const [],
    this.calories = 0,
  });

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    List<Ingredient> parseIngredients(dynamic list) {
      if (list == null) return [];
      return (list as List)
          .map((e) => e is String
              ? Ingredient(name: e, emoji: '🥄')
              : Ingredient.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<RecipeStep> parseSteps(dynamic list) {
      if (list == null) return [];
      int idx = 1;
      return (list as List).map((e) {
        if (e is String) {
          return RecipeStep(stepNumber: idx++, instruction: e);
        }
        return RecipeStep.fromJson(e as Map<String, dynamic>);
      }).toList();
    }

    return Recipe(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🍽️',
      requiredIngredients: parseIngredients(json['required_ingredients'] ?? json['ingredients']),
      optionalIngredients: parseIngredients(json['optional_ingredients']),
      steps: parseSteps(json['steps']),
      prepTimeMinutes: json['prep_time_minutes'] as int? ?? 10,
      cookTimeMinutes: json['cook_time_minutes'] as int? ?? 20,
      servings: json['servings'] as int? ?? 2,
      difficulty: json['difficulty'] as String? ?? 'easy',
      tags: List<String>.from(json['tags'] ?? []),
      calories: json['calories'] as int? ?? 0,
    );
  }
}
