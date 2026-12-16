import '../../models/user_model.dart';
import '../../models/recipe_model.dart';

abstract interface class AuthenticationService {
  String? get currentUid;
  Stream<UserModel?> get userChanges;

  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);
  Future<UserModel> updateProfile(UserModel user);
  Future<void> signOut();
}

abstract interface class RecipeService {
  Future<List<RecipeModel>> fetchApproved();
  Future<List<RecipeModel>> fetchMine(String userId);
  Future<void> save(RecipeModel recipe);
  Future<void> delete(String recipeId);
  Future<void> approve(String recipeId);
  Future<void> reject(String recipeId);
  Future<void> setFavorite(String userId, String recipeId, bool favorite);
}

abstract interface class ImageStorageService {
  Future<String> uploadRecipeImage(String userId, String localPath);
}
