import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/recipe_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ingredient_chip.dart';
import 'results_screen.dart';

class IngredientsScreen extends StatefulWidget {
  final List<Ingredient> ingredients;

  const IngredientsScreen({super.key, required this.ingredients});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  late List<Ingredient> _ingredients;
  final _recipeService = RecipeService();
  final _storageService = StorageService();
  final _textController = TextEditingController();
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _ingredients = List.from(widget.ingredients);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _removeIngredient(Ingredient ing) {
    setState(() => _ingredients.remove(ing));
  }

  void _addIngredient(String name) {
    if (name.trim().isEmpty) return;
    final ing = Ingredient(name: name.trim(), emoji: '🥄');
    if (!_ingredients.contains(ing)) {
      setState(() => _ingredients.add(ing));
    }
    _textController.clear();
  }

  Future<void> _generateRecipes() async {
    if (_ingredients.isEmpty) return;
    setState(() => _isGenerating = true);

    try {
      await _storageService.saveHistory(_ingredients);
      final recipes =
          await _recipeService.generateRecipes(_ingredients, count: 3);
      if (!mounted) return;
      setState(() => _isGenerating = false);
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) =>
              ResultsScreen(recipes: recipes, ingredients: _ingredients),
          transitionsBuilder: (_, animation, __, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut)),
              child: child,
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isGenerating = false);
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes ingrédients'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Success banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppTheme.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Text('✅', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_ingredients.length} ingrédient${_ingredients.length > 1 ? 's' : ''} détecté${_ingredients.length > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                              const Text(
                                'Tu peux modifier la liste avant de générer',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Ingredient chips
                  const Text(
                    'Ingrédients détectés',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ingredients.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'Aucun ingrédient — ajoutes-en manuellement.',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _ingredients
                              .map((ing) => IngredientChip(
                                    ingredient: ing,
                                    onDelete: () => _removeIngredient(ing),
                                  ))
                              .toList(),
                        ),
                  const SizedBox(height: 24),

                  // Add ingredient
                  const Text(
                    'Ajouter un ingrédient',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          decoration: InputDecoration(
                            hintText: 'Ex: poulet, pâtes, courgette...',
                            hintStyle: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 14),
                            filled: true,
                            fillColor: AppTheme.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          onSubmitted: _addIngredient,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _addIngredient(_textController.text),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 24),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Generate CTA
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _ingredients.isEmpty || _isGenerating
                    ? null
                    : _generateRecipes,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                ),
                child: _isGenerating
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5),
                          ),
                          SizedBox(width: 12),
                          Text('Génération des recettes...'),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('👨‍🍳', style: TextStyle(fontSize: 20)),
                          SizedBox(width: 10),
                          Text('Générer mes recettes'),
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
