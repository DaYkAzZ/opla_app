import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';

class StorageService {
  static const _keyFavorites = 'opla_favorites';
  static const _keyHistory = 'opla_history';

  // ── Favorites ──────────────────────────────────────────────────────────────

  Future<List<Recipe>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_keyFavorites) ?? [];
    return raw
        .map((e) => Recipe.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveFavorite(Recipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    if (!favorites.any((r) => r.id == recipe.id)) {
      favorites.add(recipe);
    }
    await prefs.setStringList(
      _keyFavorites,
      favorites.map((r) => jsonEncode(_recipeToJson(r))).toList(),
    );
  }

  Future<void> removeFavorite(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.removeWhere((r) => r.id == recipeId);
    await prefs.setStringList(
      _keyFavorites,
      favorites.map((r) => jsonEncode(_recipeToJson(r))).toList(),
    );
  }

  Future<bool> isFavorite(String recipeId) async {
    final favorites = await getFavorites();
    return favorites.any((r) => r.id == recipeId);
  }

  // ── Scan History ───────────────────────────────────────────────────────────

  Future<List<List<Ingredient>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_keyHistory) ?? [];
    return raw.map((e) {
      final list = jsonDecode(e) as List;
      return list
          .map((i) => Ingredient.fromJson(i as Map<String, dynamic>))
          .toList();
    }).toList();
  }

  Future<void> saveHistory(List<Ingredient> ingredients) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();
    history.insert(0, ingredients);
    final trimmed = history.take(10).toList(); // garder 10 derniers
    await prefs.setStringList(
      _keyHistory,
      trimmed
          .map((list) =>
              jsonEncode(list.map((i) => i.toJson()).toList()))
          .toList(),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Map<String, dynamic> _recipeToJson(Recipe r) => {
        'id': r.id,
        'title': r.title,
        'description': r.description,
        'emoji': r.emoji,
        'difficulty': r.difficulty,
        'prep_time_minutes': r.prepTimeMinutes,
        'cook_time_minutes': r.cookTimeMinutes,
        'servings': r.servings,
        'calories': r.calories,
        'tags': r.tags,
        'required_ingredients':
            r.requiredIngredients.map((i) => i.toJson()).toList(),
        'optional_ingredients':
            r.optionalIngredients.map((i) => i.toJson()).toList(),
        'steps': r.steps
            .map((s) => {
                  'step': s.stepNumber,
                  'instruction': s.instruction,
                  if (s.duration != null)
                    'duration_minutes': s.duration!.inMinutes,
                })
            .toList(),
      };
}
