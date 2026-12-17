import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/recipe_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class RecipeDetailsScreen extends StatefulWidget {
  const RecipeDetailsScreen({
    super.key,
    required this.recipe,
    required this.isFavorite,
    required this.onFavorite,
    this.onEdit,
    this.onDelete,
  });

  final RecipeModel recipe;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final Set<int> _checkedIngredients = {};
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.cream,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: _isFavorite ? 'Remove favorite' : 'Save favorite',
                onPressed: () {
                  widget.onFavorite();
                  setState(() => _isFavorite = !_isFavorite);
                },
                icon: Icon(
                  _isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isFavorite ? AppColors.orange : Colors.white,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: .28),
                ),
              ),
              if (widget.onEdit != null)
                IconButton(
                  tooltip: 'Edit recipe',
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: .28),
                  ),
                ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FoodImage(url: recipe.imageUrl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: .28),
                          Colors.transparent,
                          Colors.black.withValues(alpha: .55),
                        ],
                        stops: const [0, .45, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 25,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (recipe.isSample) const SampleLabel(light: true),
                        const SizedBox(height: 10),
                        Text(
                          recipe.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${recipe.cuisine} cuisine  ·  ${recipe.category}  ·  by ${recipe.author}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        if (!recipe.isApproved) ...[
                          const SizedBox(height: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'PENDING REVIEW',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 38),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  recipe.description,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _stat(
                      Icons.schedule_rounded,
                      '${recipe.prepMinutes} min',
                      'Prep',
                    ),
                    _stat(
                      Icons.local_fire_department_rounded,
                      '${recipe.cookMinutes} min',
                      'Cook',
                    ),
                    _stat(
                      Icons.timer_rounded,
                      '${recipe.totalMinutes} min',
                      'Total',
                    ),
                    _stat(
                      Icons.signal_cellular_alt_rounded,
                      recipe.difficulty,
                      'Level',
                    ),
                    _stat(
                      Icons.restaurant_rounded,
                      '${recipe.servings}',
                      'Serves',
                    ),
                  ],
                ),
                const SizedBox(height: 27),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ingredients',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    Text(
                      '${_checkedIngredients.length}/${recipe.ingredients.length} ready',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Tap an item to check it off',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                ...List.generate(recipe.ingredients.length, (index) {
                  final checked = _checkedIngredients.contains(index);
                  return CheckboxListTile(
                    value: checked,
                    onChanged: (value) => setState(() {
                      if (value == true) {
                        _checkedIngredients.add(index);
                      } else {
                        _checkedIngredients.remove(index);
                      }
                    }),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.sage,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      recipe.ingredients[index],
                      style: TextStyle(
                        color: checked ? AppColors.muted : AppColors.brown,
                        decoration: checked ? TextDecoration.lineThrough : null,
                        fontSize: 14,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Text(
                  'Let’s cook',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 15),
                ...List.generate(recipe.steps.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 17),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.orange.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: AppColors.orange,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              recipe.steps[index],
                              style: const TextStyle(height: 1.5, fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (widget.onDelete != null)
                  OutlinedButton.icon(
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete my recipe'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.orange),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.brown,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
