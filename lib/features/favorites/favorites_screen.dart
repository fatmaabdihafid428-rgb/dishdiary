import 'package:flutter/material.dart';

import '../../models/recipe_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.recipes,
    required this.isFavorite,
    required this.onFavorite,
    required this.onRecipe,
  });

  final List<RecipeModel> recipes;
  final bool Function(String id) isFavorite;
  final ValueChanged<RecipeModel> onFavorite;
  final ValueChanged<RecipeModel> onRecipe;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        Text(
          'Your favorites',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 5),
        Text(
          'The recipes you want to make again.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        RecipeGrid(
          recipes: recipes,
          onTap: onRecipe,
          isFavorite: (recipe) => isFavorite(recipe.id),
          onFavorite: onFavorite,
        ),
      ],
    );
  }
}
