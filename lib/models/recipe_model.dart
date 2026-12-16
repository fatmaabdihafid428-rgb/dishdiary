class RecipeModel {
  const RecipeModel({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.prepMinutes,
    required this.cookMinutes,
    required this.difficulty,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isSample = true,
    this.isApproved = true,
    this.author = 'DishDiary Kitchen',
    this.authorId,
    this.createdAt,
    this.rating = 4.8,
  });

  final String id;
  final String name;
  final String cuisine;
  final String category;
  final String description;
  final String imageUrl;
  final int prepMinutes;
  final int cookMinutes;
  final String difficulty;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isSample;
  final bool isApproved;
  final String author;
  final String? authorId;
  final DateTime? createdAt;
  final double rating;

  int get totalMinutes => prepMinutes + cookMinutes;

  RecipeModel copyWith({
    String? id,
    String? name,
    String? cuisine,
    String? category,
    String? description,
    String? imageUrl,
    int? prepMinutes,
    int? cookMinutes,
    String? difficulty,
    int? servings,
    List<String>? ingredients,
    List<String>? steps,
    bool? isSample,
    bool? isApproved,
    String? author,
    String? authorId,
    DateTime? createdAt,
    double? rating,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      cuisine: cuisine ?? this.cuisine,
      category: category ?? this.category,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      cookMinutes: cookMinutes ?? this.cookMinutes,
      difficulty: difficulty ?? this.difficulty,
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      isSample: isSample ?? this.isSample,
      isApproved: isApproved ?? this.isApproved,
      author: author ?? this.author,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      rating: rating ?? this.rating,
    );
  }
}
