import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/sample_data/category_data.dart';
import '../../models/recipe_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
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
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String? _cuisine;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipes = widget.recipes.where((recipe) {
      final query = _query.toLowerCase();
      final textMatch =
          query.isEmpty ||
          recipe.name.toLowerCase().contains(query) ||
          recipe.cuisine.toLowerCase().contains(query) ||
          recipe.description.toLowerCase().contains(query);
      return textMatch && (_cuisine == null || recipe.cuisine == _cuisine);
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Search recipes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.orange,
              ),
              hintText: 'Try “Bariis” or “Italian”',
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All cuisines'),
                selected: _cuisine == null,
                onSelected: (_) => setState(() => _cuisine = null),
              ),
              ...sampleCategories.map(
                (category) => ChoiceChip(
                  label: Text(category.name),
                  selected: _cuisine == category.name,
                  onSelected: (_) => setState(() => _cuisine = category.name),
                  showCheckmark: false,
                  selectedColor: AppColors.paleOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${recipes.length} recipes found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          RecipeGrid(
            recipes: recipes,
            onTap: widget.onRecipe,
            isFavorite: (recipe) => widget.isFavorite(recipe.id),
            onFavorite: widget.onFavorite,
          ),
        ],
      ),
    );
  }
}
