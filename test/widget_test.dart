import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dishdiary/app.dart';
import 'package:dishdiary/data/repositories/recipe_repository.dart';
import 'package:dishdiary/data/repositories/service_interfaces.dart';
import 'package:dishdiary/models/user_model.dart';

void main() {
  testWidgets(
    'onboarding continues to the home dashboard and explore filters',
    (tester) async {
      await tester.pumpWidget(
        DishDiaryApp(
          authenticationService: _TestAuthenticationService(),
          recipeRepository: RecipeRepository.demo(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump();

      expect(find.text('Recipes that\nfeel like home.'), findsOneWidget);
      await tester.tap(find.text('Let’s get cooking'));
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
    },
  );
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
