import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dishdiary/app.dart';
import 'package:dishdiary/data/repositories/recipe_repository.dart';
import 'package:dishdiary/data/repositories/service_interfaces.dart';
import 'package:dishdiary/features/my_recipes/my_recipes_screen.dart';
import 'package:dishdiary/features/recipe_details/recipe_details_screen.dart';
import 'package:dishdiary/models/recipe_model.dart';
import 'package:dishdiary/models/user_model.dart';

void main() {
  testWidgets('restored sign-in opens the home dashboard and explore filters', (
    tester,
  ) async {
    await tester.pumpWidget(
      DishDiaryApp(
        authenticationService: _TestAuthenticationService(),
        recipeRepository: RecipeRepository.demo(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    expect(find.text('Salaan, Amina 👋'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pump();
    expect(
      find.text('A little inspiration for your next meal.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Bariis');
    await tester.pump();
    expect(find.text('1 recipes'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
    await tester.pump();
    await tester.tap(find.text('Favorites').last);
    await tester.pump();
    expect(find.text('Bariis Iskukaris'), findsWidgets);
  });

  testWidgets('guest welcome links to sign-in, registration, and discovery', (
    tester,
  ) async {
    await tester.pumpWidget(
      DishDiaryApp(
        authenticationService: _GuestAuthenticationService(),
        recipeRepository: RecipeRepository.demo(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    expect(find.text('Recipes that\nfeel like home.'), findsOneWidget);

    await tester.ensureVisible(find.text('Already have an account?  Sign in'));
    await tester.tap(find.text('Already have an account?  Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('New to DishDiary? Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Salaan, Guest 👋'), findsOneWidget);
  });

  testWidgets('a recipe card opens details and back returns to the list', (
    tester,
  ) async {
    await tester.pumpWidget(
      DishDiaryApp(
        authenticationService: _TestAuthenticationService(),
        recipeRepository: RecipeRepository.demo(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    await tester.tap(find.text('Explore').last);
    await tester.pump();
    await tester.ensureVisible(find.text('Bariis Iskukaris').last);
    await tester.tap(find.text('Bariis Iskukaris').last);
    await tester.pumpAndSettle();

    expect(find.byType(RecipeDetailsScreen), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Rinse the rice until the water runs clear; soak for 15 minutes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Bariis Iskukaris'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bariis Iskukaris'), findsWidgets);
  });

  testWidgets('saved recipes appear in the authenticated browsing list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      DishDiaryApp(
        authenticationService: _TestAuthenticationService(),
        recipeRepository: RecipeRepository.demo(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    await tester.tap(find.text('My Recipes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add your first recipe'));
    await tester.pumpAndSettle();
    await _fillRecipeForm(tester);
    await tester.tap(find.text('Add to my recipes'));
    await tester.pumpAndSettle();

    expect(find.text('Test recipe'), findsWidgets);
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Test recipe'), findsWidgets);
  });

  testWidgets('recipe form validates fields and submits category and content', (
    tester,
  ) async {
    RecipeModel? savedRecipe;
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: RecipeFormScreen(
          onSave: (recipe) async {
            savedRecipe = recipe;
          },
        ),
      ),
    );

    await _fillRecipeForm(tester);
    await tester.tap(find.text('Add to my recipes'));
    await tester.pump();
    await tester.pump();

    expect(savedRecipe, isNotNull);
    expect(savedRecipe!.name, 'Test recipe');
    expect(savedRecipe!.category, 'Dinner');
    expect(savedRecipe!.ingredients, ['1 cup rice', 'A pinch of salt']);
    expect(savedRecipe!.steps, ['Rinse the rice.', 'Cook until tender.']);
    expect(savedRecipe!.isApproved, isFalse);
  });
}

Future<void> _fillRecipeForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Test recipe');
  await tester.enterText(
    find.byType(TextFormField).at(1),
    'A recipe for a focused widget test.',
  );
  await tester.enterText(
    find.byType(TextFormField).at(6),
    '1 cup rice\nA pinch of salt',
  );
  await tester.enterText(
    find.byType(TextFormField).at(7),
    'Rinse the rice.\nCook until tender.',
  );
}

class _GuestAuthenticationService extends _TestAuthenticationService {
  @override
  String? get currentUid => null;

  @override
  Stream<UserModel?> get userChanges => Stream.value(null);
}

class _TestAuthenticationService implements AuthenticationService {
  @override
  String? get currentUid => 'test-user';

  @override
  Stream<UserModel?> get userChanges => Stream.value(
    const UserModel(
      name: 'Amina',
      email: 'amina@example.com',
      uid: 'test-user',
    ),
  );

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async => UserModel(name: name, email: email);

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async => UserModel(name: 'Amina', email: email);

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<UserModel> updateProfile(UserModel user) async => user;

  @override
  Future<void> signOut() async {}
}
