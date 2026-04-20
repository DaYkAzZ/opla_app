import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class ResultsScreen extends StatefulWidget {
  final List<Recipe> recipes;
  final List<Ingredient> ingredients;

  const ResultsScreen({
    super.key,
    required this.recipes,
    required this.ingredients,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  final _storageService = StorageService();
  Set<String> _favoriteIds = {};
  late AnimationController _listController;

  @override
  void initState() {
    super.initState();
    _listController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    _loadFavorites();
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final favs = await _storageService.getFavorites();
    setState(() => _favoriteIds = favs.map((r) => r.id).toSet());
  }

  Future<void> _toggleFavorite(Recipe recipe) async {
    if (_favoriteIds.contains(recipe.id)) {
      await _storageService.removeFavorite(recipe.id);
      setState(() => _favoriteIds.remove(recipe.id));
    } else {
      await _storageService.saveFavorite(recipe);
      setState(() => _favoriteIds.add(recipe.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes recettes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // Header summary
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: '${widget.recipes.length} recettes',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        const TextSpan(text: ' générées avec '),
                        TextSpan(
                          text: widget.ingredients
                              .map((i) => i.name)
                              .join(', '),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Recipe list
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final recipe = widget.recipes[index];
                  final delay = index * 0.15;
                  return AnimatedBuilder(
                    animation: _listController,
                    builder: (context, child) {
                      final progress = Curves.easeOut.transform(
                        (((_listController.value - delay) / (1 - delay))
                            .clamp(0.0, 1.0)),
                      );
                      return Opacity(
                        opacity: progress,
                        child: Transform.translate(
                          offset: Offset(0, 30 * (1 - progress)),
                          child: child,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: RecipeCard(
                        recipe: recipe,
                        isFavorite: _favoriteIds.contains(recipe.id),
                        onFavorite: () => _toggleFavorite(recipe),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailScreen(
                              recipe: recipe,
                              isFavorite: _favoriteIds.contains(recipe.id),
                              onFavoriteToggle: () => _toggleFavorite(recipe),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                childCount: widget.recipes.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
