import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/sample_data/category_data.dart';
import '../../models/recipe_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.recipes,
    required this.isFavorite,
    required this.onFavorite,
    required this.onRecipe,
    required this.onSearch,
    required this.onCategory,
    required this.onExplore,
    required this.userName,
  });

  final List<RecipeModel> recipes;
  final bool Function(String id) isFavorite;
  final ValueChanged<RecipeModel> onFavorite;
  final ValueChanged<RecipeModel> onRecipe;
  final VoidCallback onSearch;
  final ValueChanged<String> onCategory;
  final VoidCallback onExplore;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final somali = recipes
        .where((recipe) => recipe.cuisine == 'Somali')
        .take(6)
        .toList();
    final international = recipes
        .where((recipe) => recipe.cuisine != 'Somali')
        .take(6)
        .toList();
    final popular = [...recipes]..sort((a, b) => b.rating.compareTo(a.rating));
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GOOD FOOD, GOOD DAY',
                        style: TextStyle(
                          color: AppColors.orange,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Salaan, $userName 👋',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'What are we cooking today?',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.paleOrange,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.restaurant_menu_rounded,
                    color: AppColors.orange,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          sliver: SliverToBoxAdapter(
            child: InkWell(
              onTap: onSearch,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.orange),
                    SizedBox(width: 10),
                    Text(
                      'Find your next favorite recipe',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    Spacer(),
                    Icon(Icons.tune_rounded, color: AppColors.muted, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Container(
              height: 186,
              decoration: BoxDecoration(
                color: AppColors.brown,
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [AppColors.brown, Color(0xFF684B37)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -10,
                    bottom: -34,
                    child: Icon(
                      Icons.rice_bowl_rounded,
                      size: 172,
                      color: Colors.white.withValues(alpha: .08),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(21),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SampleLabel(light: true),
                        const SizedBox(height: 13),
                        const Text(
                          'A taste of home,\na world of flavor.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: onExplore,
                          child: const Row(
                            children: [
                              Text(
                                'Explore recipes',
                                style: TextStyle(
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(width: 5),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: AppColors.orange,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeading(
              title: 'Find your flavor',
              action: 'All',
              onAction: onExplore,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 112,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: sampleCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) => CategoryChip(
                category: sampleCategories[index],
                onTap: () => onCategory(sampleCategories[index].name),
              ),
            ),
          ),
        ),
        _recipeSection('Somali favorites', somali, context),
        _recipeSection('Around the world', international, context),
        _recipeSection('Popular this week', popular.take(6).toList(), context),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  SliverPadding _recipeSection(
    String title,
    List<RecipeModel> items,
    BuildContext context,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: title,
              action: 'See all',
              onAction: onExplore,
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: 222,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 13),
                itemBuilder: (context, index) {
                  final recipe = items[index];
                  return RecipeCard(
                    width: 174,
                    recipe: recipe,
                    onTap: () => onRecipe(recipe),
                    isFavorite: isFavorite(recipe.id),
                    onFavorite: () => onFavorite(recipe),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
