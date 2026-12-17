import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/recipe_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class MyRecipesScreen extends StatelessWidget {
  const MyRecipesScreen({
    super.key,
    required this.recipes,
    required this.onAdd,
    required this.onRecipe,
    required this.isFavorite,
    required this.onFavorite,
  });

  final List<RecipeModel> recipes;
  final VoidCallback onAdd;
  final ValueChanged<RecipeModel> onRecipe;
  final bool Function(String id) isFavorite;
  final ValueChanged<RecipeModel> onFavorite;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'My recipes',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            IconButton.filled(
              onPressed: onAdd,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add recipe',
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Your kitchen, your collection.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        if (recipes.isEmpty)
          EmptyState(
            icon: Icons.menu_book_rounded,
            title: 'Your cookbook starts here',
            subtitle:
                'Add a family favorite or a new dish you have been working on.',
            action: ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first recipe'),
            ),
          )
        else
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

class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key, this.recipe, required this.onSave});

  final RecipeModel? recipe;
  final Future<void> Function(RecipeModel) onSave;

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _image;
  late final TextEditingController _ingredients;
  late final TextEditingController _steps;
  late final TextEditingController _prep;
  late final TextEditingController _cook;
  late final TextEditingController _servings;
  String _cuisine = 'Somali';
  String _category = 'Dinner';
  String _difficulty = 'Easy';
  bool _saving = false;
  String? _error;

  static const _mealCategories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Dessert',
  ];

  static const _placeholderImage =
      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=1200&q=85';

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    _name = TextEditingController(text: recipe?.name ?? '');
    _description = TextEditingController(text: recipe?.description ?? '');
    _image = TextEditingController(text: recipe?.imageUrl ?? _placeholderImage);
    _ingredients = TextEditingController(
      text: recipe?.ingredients.join('\n') ?? '',
    );
    _steps = TextEditingController(text: recipe?.steps.join('\n') ?? '');
    _prep = TextEditingController(text: '${recipe?.prepMinutes ?? 15}');
    _cook = TextEditingController(text: '${recipe?.cookMinutes ?? 30}');
    _servings = TextEditingController(text: '${recipe?.servings ?? 4}');
    _cuisine = recipe?.cuisine ?? 'Somali';
    _category = recipe?.category ?? 'Dinner';
    _difficulty = recipe?.difficulty ?? 'Easy';
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _image.dispose();
    _ingredients.dispose();
    _steps.dispose();
    _prep.dispose();
    _cook.dispose();
    _servings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.recipe != null;
    final categories = [..._mealCategories];
    if (!categories.contains(_category)) categories.insert(0, _category);
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit recipe' : 'Add a recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            const Text(
              'Share a little something delicious.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            _label('Recipe name'),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                hintText: 'e.g. Bariis Iskukaris',
              ),
              validator: _required,
            ),
            const SizedBox(height: 15),
            _label('Description'),
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'What makes this recipe special?',
              ),
              validator: _required,
            ),
            const SizedBox(height: 15),
            _label('Cuisine'),
            DropdownButtonFormField<String>(
              initialValue: _cuisine,
              decoration: const InputDecoration(),
              items:
                  const [
                        'Somali',
                        'Italian',
                        'Asian',
                        'Middle Eastern',
                        'American',
                        'Indian',
                        'Healthy meals',
                        'Desserts',
                        'Breakfast',
                      ]
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
              onChanged: (value) =>
                  setState(() => _cuisine = value ?? _cuisine),
            ),
            const SizedBox(height: 15),
            _label('Meal category'),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(),
              items: categories
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: 15),
            _label('Food photo URL'),
            TextFormField(
              controller: _image,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'Paste a secure image URL',
              ),
              validator: _validateImageUrl,
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: _numberField('Prep (min)', _prep)),
                const SizedBox(width: 10),
                Expanded(child: _numberField('Cook (min)', _cook)),
                const SizedBox(width: 10),
                Expanded(
                  child: _numberField('Servings', _servings, minimum: 1),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _label('Difficulty'),
            DropdownButtonFormField<String>(
              initialValue: _difficulty,
              items: const ['Easy', 'Medium', 'Hard']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _difficulty = value ?? _difficulty),
            ),
            const SizedBox(height: 15),
            _label('Ingredients · one per line'),
            TextFormField(
              controller: _ingredients,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: '2 cups rice\n1 onion, diced',
              ),
              validator: _listRequired,
            ),
            const SizedBox(height: 15),
            _label('Cooking steps · one per line'),
            TextFormField(
              controller: _steps,
              minLines: 4,
              maxLines: 9,
              decoration: const InputDecoration(
                hintText: 'Rinse and soak the rice.\nWarm the oil in a pan.',
              ),
              validator: _listRequired,
            ),
            const SizedBox(height: 22),
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(editing ? Icons.save_rounded : Icons.add_rounded),
              label: Text(
                _saving
                    ? 'Saving...'
                    : editing
                    ? 'Save changes'
                    : 'Add to my recipes',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            const SizedBox(height: 10),
            const Text(
              'Your recipe is saved to your Firebase account. New community recipes are reviewed before publication.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );

  Widget _numberField(
    String label,
    TextEditingController controller, {
    int minimum = 0,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          ),
          validator: (value) {
            final number = int.tryParse(value ?? '');
            return number == null || number < minimum
                ? minimum == 0
                      ? 'Enter a non-negative number'
                      : 'Enter at least $minimum'
                : null;
          },
        ),
      ],
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String? _listRequired(String? value) {
    if (value == null || value.trim().isEmpty) return 'Add at least one item';
    final lines = value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      return 'Add at least one item';
    }
    if (lines.length > 10) return 'Use 10 entries or fewer';
    return null;
  }

  String? _validateImageUrl(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Enter a valid secure image URL';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prior = widget.recipe;
    final recipe = RecipeModel(
      id: prior?.id ?? 'user-${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      cuisine: _cuisine,
      category: _category,
      description: _description.text.trim(),
      imageUrl: _image.text.trim(),
      prepMinutes: int.parse(_prep.text),
      cookMinutes: int.parse(_cook.text),
      difficulty: _difficulty,
      servings: int.parse(_servings.text),
      ingredients: _ingredients.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(),
      steps: _steps.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(),
      isSample: false,
      isApproved: prior?.isApproved ?? false,
      author: prior?.author ?? 'You',
      authorId: prior?.authorId,
      createdAt: prior?.createdAt,
      rating: prior?.rating ?? 5,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(recipe);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not save recipe: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
