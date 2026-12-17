import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../models/recipe_model.dart';
import '../../models/user_model.dart';
import '../sample_data/recipe_data.dart';
import 'service_interfaces.dart';

class RecipeRepository extends ChangeNotifier implements RecipeService {
  RecipeRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : this._(firestore, auth, false);

  RecipeRepository.demo() : this._(null, null, true);

  RecipeRepository._(this._firestore, this._auth, this._demoMode) {
    if (!_demoMode && (_firestore == null || _auth == null)) {
      throw ArgumentError('Provide both FirebaseFirestore and FirebaseAuth.');
    }
  }

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;
  final bool _demoMode;
  final Map<String, RecipeModel> _remoteApproved = {};
  final Map<String, RecipeModel> _remoteMine = {};
  final Map<String, RecipeModel> _remotePending = {};
  final Map<String, RecipeModel> _demoOverrides = {};
  final Set<String> _favoriteIds = {};
  final Set<String> _demoDeleted = {};
  final List<UserModel> _users = [];
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  String? _userId;
  bool _isAdmin = false;
  Object? _lastError;

  Object? get lastError => _lastError;
  bool get isAdmin => _isAdmin;
  List<UserModel> get users => List.unmodifiable(_users);

  List<RecipeModel> get all => _merge([
    if (_demoMode) ..._visibleSamples,
    ..._remoteApproved.values,
    ..._remoteMine.values,
    if (_isAdmin) ..._remotePending.values,
  ]);

  List<RecipeModel> get approved => _merge([
    ..._visibleSamples.where((recipe) => recipe.isApproved),
    ..._remoteApproved.values,
  ]);

  List<RecipeModel> get browseable =>
      _merge([...approved, ...mine.where((recipe) => !recipe.isApproved)]);

  List<RecipeModel> get pending => _demoMode
      ? _merge([
          ..._visibleSamples.where((recipe) => !recipe.isApproved),
          ..._remotePending.values,
        ])
      : List.unmodifiable(_remotePending.values);

  List<RecipeModel> get favorites => List.unmodifiable(
    _merge([...approved, if (_demoMode) ...pending])
        .where((recipe) => _favoriteIds.contains(recipe.id)),
  );

  List<RecipeModel> get mine => _demoMode
      ? _merge([
          ..._visibleSamples.where((recipe) => recipe.author == 'You'),
          ..._remoteMine.values,
        ])
      : List.unmodifiable(_remoteMine.values);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Iterable<RecipeModel> get _visibleSamples sync* {
    for (final sample in sampleRecipes) {
      if (_demoDeleted.contains(sample.id)) continue;
      yield _demoOverrides[sample.id] ?? sample;
    }
  }

  List<RecipeModel> search({String query = '', String? cuisine}) {
    final normalized = query.trim().toLowerCase();
    return approved.where((recipe) {
      final matchesText =
          normalized.isEmpty ||
          recipe.name.toLowerCase().contains(normalized) ||
          recipe.cuisine.toLowerCase().contains(normalized) ||
          recipe.description.toLowerCase().contains(normalized);
      return matchesText && (cuisine == null || recipe.cuisine == cuisine);
    }).toList();
  }

  RecipeModel? byId(String id) {
    for (final recipe in _merge([
      ..._visibleSamples.where((recipe) => _demoMode || recipe.isApproved),
      ..._remoteApproved.values,
      ..._remoteMine.values,
      if (_isAdmin) ..._remotePending.values,
    ])) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void bindUser(String? userId, {required bool isAdmin}) {
    if (_demoMode) return;
    if (_userId == userId && _isAdmin == isAdmin) return;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    _userId = userId;
    _isAdmin = isAdmin;
    _remoteApproved.clear();
    _remoteMine.clear();
    _remotePending.clear();
    _favoriteIds.clear();
    _users.clear();
    _lastError = null;
    notifyListeners();

    final firestore = _firestore!;
    _watchRecipes(
      firestore.collection('recipes').where('isApproved', isEqualTo: true),
      (recipes) {
        _remoteApproved
          ..clear()
          ..addEntries(recipes.map((recipe) => MapEntry(recipe.id, recipe)));
      },
    );

    if (userId == null) return;

    _watchRecipes(
      firestore.collection('recipes').where('authorId', isEqualTo: userId),
      (recipes) {
        _remoteMine
          ..clear()
          ..addEntries(recipes.map((recipe) => MapEntry(recipe.id, recipe)));
      },
    );
    _subscriptions.add(
      firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .listen((snapshot) {
            _favoriteIds
              ..clear()
              ..addAll(
                snapshot.docs.map(
                  (document) => document.data()['recipeId'] as String,
                ),
              );
            _changed();
          }, onError: _streamError),
    );

    if (_isAdmin) {
      _watchRecipes(
        firestore.collection('recipes').where('isApproved', isEqualTo: false),
        (recipes) {
          _remotePending
            ..clear()
            ..addEntries(recipes.map((recipe) => MapEntry(recipe.id, recipe)));
        },
      );
      _subscriptions.add(
        firestore.collection('users').snapshots().listen((snapshot) {
          _users
            ..clear()
            ..addAll(snapshot.docs.map(_userFromDocument));
          _changed();
        }, onError: _streamError),
      );
    }
  }

  @override
  Future<List<RecipeModel>> fetchApproved() async {
    if (_demoMode) return approved;
    final snapshot = await _firestore!
        .collection('recipes')
        .where('isApproved', isEqualTo: true)
        .get();
    return _merge([...snapshot.docs.map(_recipeFromDocument)]);
  }

  @override
  Future<List<RecipeModel>> fetchMine(String userId) async {
    if (_demoMode) return mine;
    if (_userId != userId) {
      throw StateError('You can only load recipes for the signed-in user.');
    }
    final snapshot = await _firestore!
        .collection('recipes')
        .where('authorId', isEqualTo: userId)
        .get();
    return List.unmodifiable(snapshot.docs.map(_recipeFromDocument));
  }

  @override
  Future<void> save(RecipeModel recipe) async {
    if (recipe.isSample) {
      throw StateError('Sample recipes are read-only.');
    }
    if (!_demoMode && byId(recipe.id)?.isSample == true) {
      throw StateError('Sample recipes are read-only.');
    }
    if (_demoMode) {
      _saveLocally(recipe);
      return;
    }

    final user = _auth!.currentUser;
    if (user == null) throw StateError('Sign in to save a recipe.');
    final isAdmin = await _hasAdminClaim(user);
    final creating = recipe.createdAt == null;
    if (!creating && !isAdmin && recipe.authorId != user.uid) {
      throw StateError('You can only edit your own recipes.');
    }
    if (creating && recipe.authorId != null && recipe.authorId != user.uid) {
      throw StateError('A recipe must belong to the signed-in user.');
    }

    final saved = recipe.copyWith(
      authorId: creating ? user.uid : recipe.authorId,
      author: user.displayName?.trim().isNotEmpty == true
          ? user.displayName
          : recipe.author,
      isApproved: isAdmin
          ? recipe.isApproved
          : (creating ? false : recipe.isApproved),
      createdAt: recipe.createdAt ?? DateTime.now(),
    );
    final document = _firestore!.collection('recipes').doc(recipe.id);
    final data = _recipeToDocument(saved);
    if (creating) {
      data['createdAt'] = FieldValue.serverTimestamp();
      await document.set(data);
    } else {
      if (!isAdmin) {
        data.remove('authorId');
        data.remove('authorName');
        data.remove('createdAt');
        data.remove('isApproved');
      }
      await document.update(data);
    }
    _putRemoteRecipe(saved);
    _changed();
  }

  @override
  Future<void> delete(String recipeId) async {
    final recipe = byId(recipeId);
    if (_demoMode) {
      _demoDeleted.add(recipeId);
      _demoOverrides.remove(recipeId);
      _remoteApproved.remove(recipeId);
      _remoteMine.remove(recipeId);
      _remotePending.remove(recipeId);
      _favoriteIds.remove(recipeId);
      _changed();
      return;
    }
    if (recipe?.isSample == true) {
      throw StateError('Sample recipes are read-only.');
    }
    final user = _auth!.currentUser;
    if (user == null) throw StateError('Sign in to delete a recipe.');
    final isAdmin = await _hasAdminClaim(user);
    if (!isAdmin && recipe?.authorId != user.uid) {
      throw StateError('You can only delete your own recipes.');
    }
    await _firestore!.collection('recipes').doc(recipeId).delete();
    _remoteApproved.remove(recipeId);
    _remoteMine.remove(recipeId);
    _remotePending.remove(recipeId);
    _changed();
  }

  Future<void> toggleFavorite(String recipeId) async {
    if (!_demoMode && _auth?.currentUser == null) {
      throw StateError('Sign in to save favorites.');
    }
    final previouslyFavorite = _favoriteIds.contains(recipeId);
    if (previouslyFavorite) {
      _favoriteIds.remove(recipeId);
    } else {
      _favoriteIds.add(recipeId);
    }
    _changed();
    if (_demoMode || byId(recipeId)?.isSample == true) return;
    try {
      await setFavorite(_auth!.currentUser!.uid, recipeId, !previouslyFavorite);
    } catch (_) {
      if (previouslyFavorite) {
        _favoriteIds.add(recipeId);
      } else {
        _favoriteIds.remove(recipeId);
      }
      _changed();
      rethrow;
    }
  }

  @override
  Future<void> setFavorite(
    String userId,
    String recipeId,
    bool favorite,
  ) async {
    if (_demoMode) {
      if (favorite) {
        _favoriteIds.add(recipeId);
      } else {
        _favoriteIds.remove(recipeId);
      }
      _changed();
      return;
    }
    final currentUid = _auth!.currentUser?.uid;
    if (currentUid == null || userId != currentUid) {
      throw StateError('You can only change your own favorites.');
    }
    if (byId(recipeId)?.isSample == true) {
      if (favorite) {
        _favoriteIds.add(recipeId);
      } else {
        _favoriteIds.remove(recipeId);
      }
      _changed();
      return;
    }
    final documentId = '${userId}_$recipeId';
    final reference = _firestore!.collection('favorites').doc(documentId);
    if (favorite) {
      await reference.set({
        'userId': userId,
        'recipeId': recipeId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await reference.delete();
    }
  }

  @override
  Future<void> approve(String id) async {
    if (_demoMode) {
      final recipe = byId(id);
      if (recipe != null) _saveLocally(recipe.copyWith(isApproved: true));
      return;
    }
    if (byId(id)?.isSample == true) {
      throw StateError('Sample recipes are read-only.');
    }
    final user = _auth!.currentUser;
    if (user == null || !await _hasAdminClaim(user)) {
      throw StateError('Only an administrator can approve recipes.');
    }
    await _firestore!.collection('recipes').doc(id).update({
      'isApproved': true,
    });
  }

  @override
  Future<void> reject(String id) async {
    if (_demoMode) {
      await delete(id);
      return;
    }
    if (byId(id)?.isSample == true) {
      throw StateError('Sample recipes are read-only.');
    }
    final user = _auth!.currentUser;
    if (user == null || !await _hasAdminClaim(user)) {
      throw StateError('Only an administrator can reject recipes.');
    }
    await delete(id);
  }

  void clearError() {
    _lastError = null;
  }

  void _watchRecipes(
    Query<Map<String, dynamic>> query,
    ValueChanged<List<RecipeModel>> onRecipes,
  ) {
    _subscriptions.add(
      query.snapshots().listen((snapshot) {
        onRecipes(snapshot.docs.map(_recipeFromDocument).toList());
        _changed();
      }, onError: _streamError),
    );
  }

  void _streamError(Object error, StackTrace stackTrace) {
    _lastError = error;
    notifyListeners();
  }

  void _changed() {
    _lastError = null;
    notifyListeners();
  }

  Future<bool> _hasAdminClaim(User user) async {
    final token = await user.getIdTokenResult();
    return token.claims?['admin'] == true;
  }

  void _saveLocally(RecipeModel recipe) {
    if (sampleRecipes.any((sample) => sample.id == recipe.id)) {
      _demoOverrides[recipe.id] = recipe;
      _demoDeleted.remove(recipe.id);
    }
    _remoteApproved.remove(recipe.id);
    _remotePending.remove(recipe.id);
    _remoteMine.remove(recipe.id);
    if (recipe.author == 'You' || recipe.authorId == _userId) {
      _remoteMine[recipe.id] = recipe;
    }
    if (recipe.isApproved) {
      _remoteApproved[recipe.id] = recipe;
    } else {
      _remotePending[recipe.id] = recipe;
    }
    _changed();
  }

  void _putRemoteRecipe(RecipeModel recipe) {
    _remoteApproved.remove(recipe.id);
    _remoteMine.remove(recipe.id);
    _remotePending.remove(recipe.id);
    if (recipe.authorId == _userId) _remoteMine[recipe.id] = recipe;
    if (recipe.isApproved) {
      _remoteApproved[recipe.id] = recipe;
    } else if (_isAdmin) {
      _remotePending[recipe.id] = recipe;
    }
  }

  List<RecipeModel> _merge(Iterable<RecipeModel> recipes) {
    final merged = <String, RecipeModel>{};
    for (final recipe in recipes) {
      var id = recipe.id;
      final existing = merged[id];
      if (existing != null && existing.isSample != recipe.isSample) {
        if (existing.isSample) {
          var sampleId = 'sample-$id';
          while (merged.containsKey(sampleId)) {
            sampleId = 'sample-$sampleId';
          }
          merged[sampleId] = existing.copyWith(id: sampleId);
        } else {
          id = 'sample-$id';
          while (merged.containsKey(id)) {
            id = 'sample-$id';
          }
        }
      }
      merged[id] = id == recipe.id ? recipe : recipe.copyWith(id: id);
    }
    return List.unmodifiable(merged.values);
  }

  RecipeModel _recipeFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    return _recipeFromData(document.id, document.data());
  }

  RecipeModel _recipeFromData(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    return RecipeModel(
      id: id,
      name: data['title'] as String? ?? data['name'] as String? ?? '',
      cuisine: data['cuisine'] as String? ?? data['category'] as String? ?? '',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      prepMinutes: data['prepMinutes'] as int? ?? 0,
      cookMinutes: data['cookMinutes'] as int? ?? 0,
      difficulty: data['difficulty'] as String? ?? 'Easy',
      servings: data['servings'] as int? ?? 1,
      ingredients: _stringList(data['ingredients']),
      steps: _stringList(data['instructions'] ?? data['steps']),
      isSample: false,
      isApproved: data['isApproved'] == true,
      author: data['authorName'] as String? ?? 'DishDiary Cook',
      authorId: data['authorId'] as String?,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
      rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
    );
  }

  Map<String, dynamic> _recipeToDocument(RecipeModel recipe) => {
    'id': recipe.id,
    'title': recipe.name,
    'description': recipe.description,
    'ingredients': recipe.ingredients,
    'instructions': recipe.steps,
    'category': recipe.category,
    'cuisine': recipe.cuisine,
    'imageUrl': recipe.imageUrl,
    'authorId': recipe.authorId ?? _userId,
    'authorName': recipe.author,
    'isApproved': recipe.isApproved,
    'prepMinutes': recipe.prepMinutes,
    'cookMinutes': recipe.cookMinutes,
    'difficulty': recipe.difficulty,
    'servings': recipe.servings,
    'rating': recipe.rating,
  };

  List<String> _stringList(Object? value) {
    if (value is! Iterable) return const [];
    return value.whereType<String>().toList(growable: false);
  }

  UserModel _userFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return UserModel(
      uid: document.id,
      name: data['name'] as String? ?? 'DishDiary Cook',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'user',
      bio: data['bio'] as String? ?? '',
    );
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
