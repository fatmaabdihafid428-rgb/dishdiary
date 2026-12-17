import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/firebase_authentication_service.dart';
import 'data/repositories/recipe_repository.dart';
import 'data/repositories/service_interfaces.dart';
import 'features/admin/admin_screens.dart';
import 'features/authentication/auth_screens.dart';
import 'features/explore/explore_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/home/home_screen.dart';
import 'features/my_recipes/my_recipes_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_screens.dart';
import 'features/recipe_details/recipe_details_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/splash/firebase_initialization_error_screen.dart';
import 'features/splash/splash_screen.dart';
import 'models/recipe_model.dart';
import 'models/user_model.dart';

class DishDiaryApp extends StatefulWidget {
  const DishDiaryApp({
    super.key,
    this.initializationError,
    this.authenticationService,
    this.recipeRepository,
  });

  final String? initializationError;
  final AuthenticationService? authenticationService;
  final RecipeRepository? recipeRepository;

  @override
  State<DishDiaryApp> createState() => _DishDiaryAppState();
}

class _DishDiaryAppState extends State<DishDiaryApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final RecipeRepository _recipes;
  late final AuthenticationService _authentication;
  StreamSubscription<UserModel?>? _authSubscription;
  Timer? _splashTimer;
  UserModel _user = const UserModel(name: 'Guest', email: '');
  int _tab = 0;
  bool _splash = true;
  bool _onboarding = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    if (widget.initializationError != null) return;
    _authentication =
        widget.authenticationService ?? FirebaseAuthenticationService();
    _recipes =
        widget.recipeRepository ??
        RecipeRepository(
          firestore: FirebaseFirestore.instance,
          auth: FirebaseAuth.instance,
        );
    _recipes.addListener(_onRecipesChanged);
    _authSubscription = _authentication.userChanges.listen(
      (user) {
        if (!mounted) return;
        setState(() {
          _isAuthenticated = user != null;
          _user = user ?? const UserModel(name: 'Guest', email: '');
          if (user != null) _onboarding = false;
        });
        _recipes.bindUser(user?.uid, isAdmin: user?.role == 'admin');
      },
      onError: (Object error, StackTrace stackTrace) {
        if (mounted) _showMessage('Could not load your account: $error');
      },
    );
    _splashTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _splash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _authSubscription?.cancel();
    if (widget.initializationError == null) {
      _recipes
        ..removeListener(_onRecipesChanged)
        ..dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'DishDiary',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: widget.initializationError != null
          ? FirebaseInitializationErrorScreen(
              message: widget.initializationError!,
            )
          : _splash
          ? const SplashScreen()
          : _onboarding
          ? OnboardingScreen(
              onContinue: () => setState(() => _onboarding = false),
              onLogin: () {
                setState(() => _onboarding = false);
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _openAuth(),
                );
              },
            )
          : _mainShell(),
    );
  }

  void _onRecipesChanged() {
    if (!mounted) return;
    final error = _recipes.lastError;
    setState(() {});
    if (error != null) {
      _recipes.clearError();
      _showMessage('Could not sync recipe data: $error');
    }
  }

  void _showMessage(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(message)));
    });
  }

  Widget _mainShell() {
    final browseable = _recipes.browseable;
    final pages = <Widget>[
      HomeScreen(
        recipes: browseable,
        userName: _user.name.split(' ').first,
        isFavorite: _recipes.isFavorite,
        onFavorite: _toggleFavorite,
        onRecipe: _openRecipe,
        onSearch: _openSearch,
        onCategory: _openCategory,
        onExplore: () => setState(() => _tab = 1),
      ),
      ExploreScreen(
        recipes: browseable,
        isFavorite: _recipes.isFavorite,
        onFavorite: _toggleFavorite,
        onRecipe: _openRecipe,
      ),
      FavoritesScreen(
        recipes: _recipes.favorites,
        isFavorite: _recipes.isFavorite,
        onFavorite: _toggleFavorite,
        onRecipe: _openRecipe,
      ),
      MyRecipesScreen(
        recipes: _recipes.mine,
        onAdd: () => _openRecipeForm(),
        onRecipe: _openRecipe,
        isFavorite: _recipes.isFavorite,
        onFavorite: _toggleFavorite,
      ),
      ProfileScreen(
        user: _user.copyWith(
          recipeCount: _recipes.mine.length,
          favoriteCount: _recipes.favorites.length,
        ),
        onEdit: _openEditProfile,
        onSettings: _openSettings,
        onAbout: _openAbout,
        onAdmin: _openAdmin,
        onLogin: _onProfileAuthAction,
        onMyRecipes: () => setState(() => _tab = 3),
        isAuthenticated: _isAuthenticated,
        canManageRecipes: _user.role == 'admin',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: IndexedStack(index: _tab, children: pages),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'My Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite(RecipeModel recipe) async {
    if (!_isAuthenticated) {
      _showMessage('Sign in to save your favorites.');
      _openAuth();
      return;
    }
    if (!recipe.isApproved && !_recipes.isFavorite(recipe.id)) {
      _showMessage('Only approved recipes can be saved as favorites.');
      return;
    }
    try {
      await _recipes.toggleFavorite(recipe.id);
    } catch (error) {
      if (mounted) _showMessage('Could not update favorite: $error');
    }
  }

  Future<void> _openRecipe(RecipeModel recipe) async {
    await _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(
          recipe: recipe,
          isFavorite: _recipes.isFavorite(recipe.id),
          onFavorite: () => _toggleFavorite(recipe),
          onEdit:
              (recipe.authorId != null &&
                      recipe.authorId == _authentication.currentUid) ||
                  (!_isAuthenticated && recipe.author == 'You')
              ? () => _openRecipeForm(recipe: recipe)
              : null,
          onDelete:
              (recipe.authorId != null &&
                      recipe.authorId == _authentication.currentUid) ||
                  (!_isAuthenticated && recipe.author == 'You')
              ? () => _confirmDelete(recipe)
              : null,
        ),
      ),
    );
  }

  void _openSearch() {
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => SearchScreen(
          recipes: _recipes.browseable,
          isFavorite: _recipes.isFavorite,
          onFavorite: _toggleFavorite,
          onRecipe: _openRecipe,
        ),
      ),
    );
  }

  void _openCategory(String category) {
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => CategoryScreen(
          category: category,
          recipes: _recipes.browseable,
          isFavorite: _recipes.isFavorite,
          onFavorite: _toggleFavorite,
          onRecipe: _openRecipe,
        ),
      ),
    );
  }

  Future<void> _openRecipeForm({
    RecipeModel? recipe,
    bool admin = false,
  }) async {
    if (!_isAuthenticated) {
      _showMessage('Sign in to add or edit your recipes.');
      _openAuth();
      return;
    }
    final saved = await _navigatorKey.currentState!.push<RecipeModel>(
      MaterialPageRoute(
        builder: (context) => RecipeFormScreen(
          recipe: recipe,
          onSave: (value) async {
            await _recipes.save(value);
            if (mounted && context.mounted) {
              Navigator.of(context).pop(value);
            }
          },
        ),
      ),
    );
    if (saved == null || !mounted) return;
    if (!admin && recipe == null) setState(() => _tab = 3);
    _showMessage(
      recipe == null ? 'Recipe submitted for review' : 'Recipe changes saved',
    );
  }

  Future<void> _confirmDelete(RecipeModel recipe) async {
    final confirmed = await showDialog<bool>(
      context: _navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        title: const Text('Delete this recipe?'),
        content: Text('${recipe.name} will be removed from your cookbook.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _recipes.delete(recipe.id);
    } catch (error) {
      if (mounted) _showMessage('Could not delete recipe: $error');
      return;
    }
    if (!mounted) return;
    _navigatorKey.currentState!.pop();
    _showMessage('Recipe deleted');
  }

  void _openEditProfile() {
    if (!_isAuthenticated) {
      _showMessage('Sign in to edit your profile.');
      _openAuth();
      return;
    }
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          user: _user,
          onSave: (user) async {
            try {
              final saved = await _authentication.updateProfile(user);
              if (!mounted || !context.mounted) return;
              setState(() => _user = saved);
              final emailChanged = saved.email != user.email;
              Navigator.of(context).pop();
              _showMessage(
                emailChanged
                    ? 'Profile saved. Confirm your new email from your inbox.'
                    : 'Profile updated',
              );
            } catch (error) {
              if (mounted) _showMessage('Could not update profile: $error');
            }
          },
        ),
      ),
    );
  }

  void _openSettings() {
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => SettingsScreen(onAbout: _openAbout),
      ),
    );
  }

  void _openAbout() {
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(builder: (context) => const AboutScreen()),
    );
  }

  void _openAuth({bool register = false, bool replace = false}) {
    final route = MaterialPageRoute<void>(
      builder: (context) => AuthScreen(
        register: register,
        onSubmit: (name, email, password) async {
          final user = register
              ? await _authentication.register(
                  name: name,
                  email: email,
                  password: password,
                )
              : await _authentication.signIn(email: email, password: password);
          if (!mounted || !context.mounted) return;
          setState(() {
            _user = user;
            _isAuthenticated = true;
          });
          _recipes.bindUser(user.uid, isAdmin: user.role == 'admin');
          Navigator.of(context).pop();
          _showMessage(register ? 'Account created' : 'Signed in');
        },
        onSwitch: () => _openAuth(register: !register, replace: true),
        onPasswordReset: _authentication.sendPasswordResetEmail,
      ),
    );
    if (replace) {
      _navigatorKey.currentState!.pushReplacement(route);
    } else {
      _navigatorKey.currentState!.push(route);
    }
  }

  void _openAdmin() {
    if (_user.role != 'admin') {
      _showMessage('Administrator access is required.');
      return;
    }
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => AdminDashboardScreen(
          recipeCount: _recipes.approved.length,
          pendingCount: _recipes.pending.length,
          onManage: _openManageRecipes,
          onApprovals: _openApprovals,
          onUsers: _openUsers,
        ),
      ),
    );
  }

  void _openManageRecipes() {
    if (_user.role != 'admin') {
      _showMessage('Administrator access is required.');
      return;
    }
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, refresh) => ManageRecipesScreen(
            recipes: _recipes.all,
            onEdit: (recipe) async {
              await _openRecipeForm(recipe: recipe, admin: true);
              refresh(() {});
            },
            onDelete: (recipe) async {
              final confirmed = await _confirmAdminDelete(recipe);
              if (!confirmed) return;
              try {
                await _recipes.delete(recipe.id);
                refresh(() {});
              } catch (error) {
                _showMessage('Could not delete recipe: $error');
              }
            },
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmAdminDelete(RecipeModel recipe) async {
    return await showDialog<bool>(
          context: _navigatorKey.currentContext!,
          builder: (context) => AlertDialog(
            title: const Text('Delete recipe?'),
            content: Text('Remove ${recipe.name} from the recipe library?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _openApprovals() {
    if (_user.role != 'admin') {
      _showMessage('Administrator access is required.');
      return;
    }
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, refresh) => RecipeApprovalScreen(
            recipes: _recipes.pending,
            onApprove: (recipe) async {
              try {
                await _recipes.approve(recipe.id);
                refresh(() {});
                _showMessage('${recipe.name} approved');
              } catch (error) {
                _showMessage('Could not approve recipe: $error');
              }
            },
            onReject: (recipe) async {
              final confirmed = await _confirmAdminDelete(recipe);
              if (!confirmed) return;
              try {
                await _recipes.reject(recipe.id);
                refresh(() {});
              } catch (error) {
                _showMessage('Could not reject recipe: $error');
              }
            },
            onEdit: (recipe) async {
              await _openRecipeForm(recipe: recipe, admin: true);
              refresh(() {});
            },
          ),
        ),
      ),
    );
  }

  void _openUsers() {
    if (_user.role != 'admin') {
      _showMessage('Administrator access is required.');
      return;
    }
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => AdminUsersScreen(
          users: _recipes.users,
          verifiedAdminUid: _user.uid,
        ),
      ),
    );
  }

  Future<void> _onProfileAuthAction() async {
    if (!_isAuthenticated) {
      _openAuth();
      return;
    }
    try {
      await _authentication.signOut();
      if (mounted) _showMessage('Signed out');
    } catch (error) {
      if (mounted) _showMessage('Could not sign out: $error');
    }
  }
}
