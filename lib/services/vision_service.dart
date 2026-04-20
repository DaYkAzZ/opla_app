import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/ingredient.dart';
import 'api_config.dart';

class VisionService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/${ApiConfig.geminiModel}:generateContent';

  /// Analyse une image et retourne la liste des ingrédients détectés.
  Future<List<Ingredient>> detectIngredients(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);
    final mimeType = _getMimeType(imageFile.path);

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': base64Image,
              }
            },
            {
              'text': '''Analyse cette image de réfrigérateur ou d'aliments.
Liste UNIQUEMENT les ingrédients alimentaires visibles.
Réponds EXCLUSIVEMENT en JSON valide, sans markdown, sans texte avant/après.
Format exact :
{
  "ingredients": [
    {"name": "tomates", "emoji": "🍅", "category": "légumes"},
    {"name": "riz", "emoji": "🍚", "category": "féculents"}
  ]
}
Catégories possibles: légumes, fruits, viandes, poissons, féculents, produits_laitiers, condiments, autres.
Si aucun ingrédient visible, retourne {"ingredients": []}.'''
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.1,
        'maxOutputTokens': 1024,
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
        final list = parsed['ingredients'] as List;
        return list
            .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Vision API error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur lors de l\'analyse de l\'image: $e');
    }
  }

  String _getMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  String _cleanJson(String text) {
    // Supprime les balises markdown code si présentes
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'```json?\n?'), '');
      cleaned = cleaned.replaceAll(RegExp(r'\n?```$'), '');
    }
    return cleaned.trim();
  }
}
