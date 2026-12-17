import 'package:flutter_test/flutter_test.dart';

import 'package:dishdiary/data/repositories/recipe_repository.dart';
import 'package:dishdiary/data/sample_data/recipe_data.dart';

void main() {
  group('RecipeRepository', () {
    test('searches by text and cuisine and hides unapproved recipes', () {
      final repository = RecipeRepository.demo();

      expect(repository.search(query: 'canjeero'), hasLength(1));
      expect(repository.search(cuisine: 'Somali'), hasLength(8));
      expect(repository.search(query: 'lentil'), isEmpty);
      expect(repository.pending, hasLength(1));
    });

    test('toggles favorites and supports personal recipe CRUD', () async {
      final repository = RecipeRepository.demo();
      final recipe = sampleRecipes.first.copyWith(
        id: 'my-bariis',
        name: 'My Bariis',
        author: 'You',
        isSample: false,
      );

      await repository.save(recipe);
      expect(repository.mine.single.name, 'My Bariis');

      await repository.save(recipe.copyWith(name: 'Sunday Bariis'));
      expect(repository.byId(recipe.id)?.name, 'Sunday Bariis');

      await repository.toggleFavorite(recipe.id);
      expect(repository.favorites.single.id, recipe.id);
      await repository.toggleFavorite(recipe.id);
      expect(repository.favorites, isEmpty);

      await repository.delete(recipe.id);
      expect(repository.mine, isEmpty);
      expect(repository.byId(recipe.id), isNull);
    });

    test('approves and rejects community submissions', () async {
      final repository = RecipeRepository.demo();
      final pending = repository.pending.single;

      await repository.approve(pending.id);
      expect(repository.pending, isEmpty);
      expect(repository.byId(pending.id)?.isApproved, isTrue);

      await repository.reject(pending.id);
      expect(repository.byId(pending.id), isNull);
    });

    test(
      'keeps sample recipes and personal pending recipes browseable',
      () async {
        final repository = RecipeRepository.demo();
        final sample = sampleRecipes.first;
        final submission = sample.copyWith(
          id: 'my-pending-recipe',
          name: 'My pending recipe',
          author: 'You',
          authorId: 'test-user',
          isSample: false,
          isApproved: false,
          createdAt: DateTime(2026),
        );

        await repository.save(submission);

        expect(repository.browseable, contains(sample));
        expect(repository.browseable, contains(submission));
        expect(repository.approved, isNot(contains(submission)));
        expect(repository.mine, contains(submission));
      },
    );
  });
}
