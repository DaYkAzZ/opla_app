import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ingredient.dart';
import '../models/recipe.dart';
import 'api_config.dart';

class RecipeService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/${ApiConfig.geminiModel}:generateContent';

  /// Génère des recettes à partir d'une liste d'ingrédients.
  Future<List<Recipe>> generateRecipes(
    List<Ingredient> ingredients, {
    int count = 3,
    String? dietaryPreference,
  }) async {
    final ingredientNames = ingredients.map((i) => i.name).join(', ');
    final prefText = dietaryPreference != null
        ? 'Préférence alimentaire: $dietaryPreference.'
        : '';

    final prompt = '''Tu es un chef cuisinier expert. 
Ingrédients disponibles: $ingredientNames.
$prefText
Génère exactement $count recettes réalisables avec ces ingrédients (ou une partie).
Réponds EXCLUSIVEMENT en JSON valide, sans markdown, sans texte avant/après.
Format exact:
{
  "recipes": [
    {
      "id": "1",
      "title": "Salade de riz aux tomates",
      "description": "Une recette fraîche et légère parfaite pour l'été.",
      "emoji": "🥗",
      "difficulty": "easy",
      "prep_time_minutes": 10,
      "cook_time_minutes": 20,
      "servings": 2,
      "calories": 320,
      "tags": ["végétarien", "rapide"],
      "required_ingredients": [
        {"name": "riz", "emoji": "🍚", "category": "féculents"},
        {"name": "tomates", "emoji": "🍅", "category": "légumes"}
      ],
      "optional_ingredients": [
        {"name": "persil", "emoji": "🌿", "category": "condiments"}
      ],
      "steps": [
        {"step": 1, "instruction": "Faire cuire le riz selon les instructions du paquet.", "duration_minutes": 15},
        {"step": 2, "instruction": "Couper les tomates en dés.", "duration_minutes": 3},
        {"step": 3, "instruction": "Mélanger le riz refroidi avec les tomates. Assaisonner.", "duration_minutes": 2}
      ]
    }
  ]
}
Difficulty: "easy", "medium" ou "hard".
Assure-toi que les recettes sont variées (entrée, plat, dessert si possible).
''';

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 3000,
      }
    });

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=${ApiConfig.geminiApiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text =
            data['candidates'][0]['content']['parts'][0]['text'] as String;
        final cleaned = _cleanJson(text);
        final parsed = jsonDecode(cleaned) as Map<String, dynamic>;
        final list = parsed['recipes'] as List;
        return list
            .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Recipe API error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la génération des recettes: $e');
    }
  }

  String _cleanJson(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'```json?\n?'), '');
      cleaned = cleaned.replaceAll(RegExp(r'\n?```$'), '');
    }
    return cleaned.trim();
  }
}
