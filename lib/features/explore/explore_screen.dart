import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/sample_data/category_data.dart';
import '../../models/recipe_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.recipes,
    required this.isFavorite,
    required this.onFavorite,
    required this.onRecipe,
    this.initialCuisine,
  });

  final List<RecipeModel> recipes;
  final bool Function(String id) isFavorite;
  final ValueChanged<RecipeModel> onFavorite;
  final ValueChanged<RecipeModel> onRecipe;
  final String? initialCuisine;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late String _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.initialCuisine ?? 'All';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.recipes.where((recipe) {
      final matchesCategory =
          _selected == 'All' ||
          recipe.cuisine == _selected ||
          recipe.category == _selected;
      final text = _query.trim().toLowerCase();
      final matchesText =
          text.isEmpty ||
          recipe.name.toLowerCase().contains(text) ||
          recipe.cuisine.toLowerCase().contains(text);
      return matchesCategory && matchesText;
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        Text('Explore', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 5),
        Text(
          'A little inspiration for your next meal.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.orange),
            hintText: 'Search dishes, cuisines...',
          ),
        ),
        const SizedBox(height: 19),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _filterChip('All'),
              ...sampleCategories.map((category) => _filterChip(category.name)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              '${filtered.length} recipes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            const Icon(Icons.tune_rounded, color: AppColors.muted, size: 18),
            const SizedBox(width: 5),
            const Text(
              'Curated for you',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 14),
        RecipeGrid(
          recipes: filtered,
          onTap: widget.onRecipe,
          isFavorite: (recipe) => widget.isFavorite(recipe.id),
          onFavorite: widget.onFavorite,
        ),
      ],
    );
  }

  Widget _filterChip(String value) {
    final selected = _selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(value),
        selected: selected,
        onSelected: (_) => setState(() => _selected = value),
        selectedColor: AppColors.orange,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? AppColors.orange : AppColors.line),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.brown,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        showCheckmark: false,
      ),
    );
  }
}

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({
    super.key,
    required this.category,
    required this.recipes,
    required this.isFavorite,
    required this.onFavorite,
    required this.onRecipe,
  });

  final String category;
  final List<RecipeModel> recipes;
  final bool Function(String id) isFavorite;
  final ValueChanged<RecipeModel> onFavorite;
  final ValueChanged<RecipeModel> onRecipe;

  @override
  Widget build(BuildContext context) {
    final categoryModel = sampleCategories.firstWhere(
      (item) => item.name == category,
      orElse: () => sampleCategories.first,
    );
    final matches = recipes
        .where(
          (recipe) => recipe.cuisine == category || recipe.category == category,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: categoryModel.color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(categoryModel.icon, size: 34, color: AppColors.brown),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    '$category recipes to bring everyone to the table.',
                    style: const TextStyle(
                      color: AppColors.brown,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          RecipeGrid(
            recipes: matches,
            onTap: onRecipe,
            isFavorite: (recipe) => isFavorite(recipe.id),
            onFavorite: onFavorite,
          ),
        ],
      ),
    );
  }
}
