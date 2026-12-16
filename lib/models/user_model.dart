class UserModel {
  const UserModel({
    required this.name,
    required this.email,
    this.uid = '',
    this.role = 'user',
    this.bio = 'Home cook, food lover, and recipe collector.',
    this.recipeCount = 0,
    this.favoriteCount = 0,
  });

  final String name;
  final String email;
  final String uid;
  final String role;
  final String bio;
  final int recipeCount;
  final int favoriteCount;

  UserModel copyWith({
    String? name,
    String? email,
    String? uid,
    String? role,
    String? bio,
    int? recipeCount,
    int? favoriteCount,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      uid: uid ?? this.uid,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      recipeCount: recipeCount ?? this.recipeCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
    );
  }
}
