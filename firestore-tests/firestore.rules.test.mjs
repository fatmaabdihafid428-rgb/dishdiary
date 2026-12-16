import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  query,
} from 'firebase/firestore';

const projectId = 'demo-dishdiary';
const firestoreRules = await readFile(
  new URL('../firestore.rules', import.meta.url),
  'utf8',
);
let environment;

function databaseFor(uid, claims = {}) {
  return environment
    .authenticatedContext(uid, {
      email: `${uid}@example.test`,
      ...claims,
    })
    .firestore();
}

function recipeData(id, authorId, isApproved = false, overrides = {}) {
  return {
    id,
    title: `Recipe ${id}`,
    description: 'A complete recipe description.',
    ingredients: ['1 cup rice', 'Salt to taste'],
    instructions: ['Rinse the rice.', 'Cook until tender.'],
    category: 'Somali',
    cuisine: 'Somali',
    imageUrl: 'https://images.unsplash.com/example.jpg',
    authorId,
    authorName: authorId,
    isApproved,
    prepMinutes: 10,
    cookMinutes: 20,
    difficulty: 'Easy',
    servings: 2,
    rating: isApproved ? 4.5 : 5,
    createdAt: new Date('2026-01-01T00:00:00.000Z'),
    ...overrides,
  };
}

function newRecipe(id, authorId, overrides = {}) {
  return {
    ...recipeData(id, authorId, false, overrides),
    createdAt: serverTimestamp(),
  };
}

function profileData(uid, overrides = {}) {
  return {
    uid,
    name: uid,
    email: `${uid}@example.test`,
    role: 'user',
    bio: '',
    createdAt: new Date('2026-01-01T00:00:00.000Z'),
    ...overrides,
  };
}

before(async () => {
  environment = await initializeTestEnvironment({
    projectId,
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules: firestoreRules,
    },
  });
});

after(async () => {
  await environment.cleanup();
});

beforeEach(async () => {
  await environment.clearFirestore();
  await environment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await Promise.all([
      setDoc(doc(firestore, 'users/alice'), profileData('alice')),
      setDoc(doc(firestore, 'users/bob'), profileData('bob')),
      setDoc(doc(firestore, 'users/moderator'), profileData('moderator')),
      setDoc(
        doc(firestore, 'recipes/approved'),
        recipeData('approved', 'alice', true),
      ),
      setDoc(
        doc(firestore, 'recipes/pending-alice'),
        recipeData('pending-alice', 'alice'),
      ),
      setDoc(
        doc(firestore, 'recipes/pending-bob'),
        recipeData('pending-bob', 'bob'),
      ),
      setDoc(doc(firestore, 'recipes/approved-second'), recipeData(
        'approved-second',
        'bob',
        true,
      )),
      setDoc(doc(firestore, 'favorites/alice_approved'), {
        userId: 'alice',
        recipeId: 'approved',
        createdAt: new Date('2026-01-01T00:00:00.000Z'),
      }),
      setDoc(doc(firestore, 'favorites/bob_approved'), {
        userId: 'bob',
        recipeId: 'approved',
        createdAt: new Date('2026-01-01T00:00:00.000Z'),
      }),
    ]);
  });
});

test('unauthenticated users read only approved recipes and cannot write', async () => {
  const unauthenticated = environment.unauthenticatedContext().firestore();

  await assertSucceeds(getDoc(doc(unauthenticated, 'recipes/approved')));
  await assertSucceeds(
    getDocs(
      query(collection(unauthenticated, 'recipes'), where('isApproved', '==', true)),
    ),
  );
  await assertFails(getDoc(doc(unauthenticated, 'recipes/pending-alice')));

  await assertFails(
    setDoc(
      doc(unauthenticated, 'users/anonymous'),
      {
        ...profileData('anonymous'),
        createdAt: serverTimestamp(),
      },
    ),
  );
  await assertFails(
    updateDoc(doc(unauthenticated, 'users/alice'), { bio: 'Changed' }),
  );
  await assertFails(deleteDoc(doc(unauthenticated, 'users/alice')));
  await assertFails(
    setDoc(
      doc(unauthenticated, 'recipes/anonymous'),
      newRecipe('anonymous', 'anonymous'),
    ),
  );
  await assertFails(
    updateDoc(doc(unauthenticated, 'recipes/approved'), {
      title: 'Changed',
    }),
  );
  await assertFails(deleteDoc(doc(unauthenticated, 'recipes/approved')));
  await assertFails(
    setDoc(doc(unauthenticated, 'favorites/anonymous_approved'), {
      userId: 'anonymous',
      recipeId: 'approved',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(unauthenticated, 'favorites/alice_approved'), {
      recipeId: 'approved-second',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(deleteDoc(doc(unauthenticated, 'favorites/alice_approved')));
});

test('users can create and edit only their own profile fields', async () => {
  const user = databaseFor('new-user');
  await assertSucceeds(
    setDoc(doc(user, 'users/new-user'), {
      ...profileData('new-user'),
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(doc(user, 'users/another-user'), {
      ...profileData('another-user'),
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    getDoc(doc(user, 'users/bob')),
  );
  await assertFails(
    updateDoc(doc(user, 'users/bob'), { bio: 'Not mine' }),
  );
  await assertFails(deleteDoc(doc(user, 'users/bob')));

  const alice = databaseFor('alice');
  await assertFails(getDocs(collection(alice, 'users')));
  await assertSucceeds(
    updateDoc(doc(alice, 'users/alice'), { bio: 'Updated profile' }),
  );
  await assertFails(
    updateDoc(doc(alice, 'users/alice'), { role: 'admin' }),
  );
  await assertFails(
    setDoc(
      doc(databaseFor('role-claim'), 'users/role-claim'),
      {
        ...profileData('role-claim', { role: 'admin' }),
        createdAt: serverTimestamp(),
      },
    ),
  );
});

test('authors create their own pending recipes and cannot alter protected fields', async () => {
  const alice = databaseFor('alice');
  await assertSucceeds(
    setDoc(
      doc(alice, 'recipes/alice-new'),
      newRecipe('alice-new', 'alice'),
    ),
  );
  await assertFails(
    setDoc(
      doc(alice, 'recipes/alice-approved'),
      newRecipe('alice-approved', 'alice', { isApproved: true }),
    ),
  );
  await assertFails(
    setDoc(
      doc(alice, 'recipes/alice-rating'),
      newRecipe('alice-rating', 'alice', { rating: 4 }),
    ),
  );

  await assertSucceeds(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      title: 'Updated title',
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      authorId: 'bob',
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      isApproved: true,
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      rating: 4,
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      ingredients: ['rice', 2],
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      instructions: ['Cook rice.', '   '],
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-alice'), {
      internalFlag: true,
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'recipes/pending-bob'), {
      title: 'Changed by another author',
    }),
  );
  await assertFails(deleteDoc(doc(alice, 'recipes/pending-bob')));
  await assertSucceeds(deleteDoc(doc(alice, 'recipes/alice-new')));
});

test('favorites are owner-scoped and can target approved recipes only', async () => {
  const alice = databaseFor('alice');
  await assertSucceeds(
    setDoc(doc(alice, 'favorites/alice_approved-second'), {
      userId: 'alice',
      recipeId: 'approved-second',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(doc(alice, 'favorites/alice_pending-alice'), {
      userId: 'alice',
      recipeId: 'pending-alice',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(doc(alice, 'favorites/bob_approved'), {
      userId: 'bob',
      recipeId: 'approved',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(alice, 'favorites/bob_approved'), {
      userId: 'alice',
      recipeId: 'approved-second',
      createdAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(getDoc(doc(alice, 'favorites/alice_approved')));
  await assertFails(getDoc(doc(alice, 'favorites/bob_approved')));
  await assertFails(deleteDoc(doc(alice, 'favorites/bob_approved')));
  await assertSucceeds(deleteDoc(doc(alice, 'favorites/alice_approved')));
});

test('profile role data cannot substitute for the trusted admin claim', async () => {
  await environment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await updateDoc(doc(firestore, 'users/alice'), { role: 'admin' });
  });
  const aliceWithoutAdminClaim = databaseFor('alice', { role: 'admin' });
  await assertFails(
    updateDoc(doc(aliceWithoutAdminClaim, 'recipes/pending-bob'), {
      isApproved: true,
    }),
  );
});

test('admins can moderate recipes and manage user profiles', async () => {
  const admin = databaseFor('moderator', { admin: true });

  const users = await assertSucceeds(getDocs(collection(admin, 'users')));
  assert.equal(users.size, 3);
  const pending = await assertSucceeds(
    getDocs(query(collection(admin, 'recipes'), where('isApproved', '==', false))),
  );
  assert.equal(pending.size, 2);
  await assertSucceeds(
    updateDoc(doc(admin, 'recipes/pending-bob'), { isApproved: true }),
  );
  await assertSucceeds(deleteDoc(doc(admin, 'recipes/pending-alice')));
  await assertSucceeds(
    updateDoc(doc(admin, 'users/alice'), { role: 'admin' }),
  );
  await assertSucceeds(deleteDoc(doc(admin, 'users/bob')));

  const roleOnlyToken = databaseFor('alice', { role: 'admin' });
  await assertFails(
    updateDoc(doc(roleOnlyToken, 'recipes/approved'), {
      isApproved: false,
    }),
  );
});

test('recipe validation rejects malformed lists, fields, and numeric values', async () => {
  const admin = databaseFor('moderator', { admin: true });
  const cases = [
    { ingredients: [2] },
    { ingredients: ['   '] },
    { ingredients: [] },
    { ingredients: '1 cup rice' },
    {
      ingredients: Array.from({ length: 10 }, (_, index) =>
        index === 9 ? 2 : `Ingredient ${index + 1}`,
      ),
    },
    {
      ingredients: Array.from({ length: 11 }, (_, index) => `Ingredient ${index + 1}`),
    },
    { instructions: [{ step: 'Cook rice.' }] },
    { instructions: [''] },
    { instructions: [] },
    { instructions: 'Cook the rice.' },
    {
      instructions: Array.from({ length: 10 }, (_, index) =>
        index === 9 ? { step: 'Invalid final step' } : `Step ${index + 1}`,
      ),
    },
    { id: 8 },
    { title: 42 },
    { description: '   ' },
    { category: 8 },
    { cuisine: null },
    { authorId: 4 },
    { authorName: '' },
    { isApproved: 'false' },
    { prepMinutes: -1 },
    { prepMinutes: '10' },
    { cookMinutes: -1 },
    { cookMinutes: null },
    { servings: 0 },
    { servings: '2' },
    { difficulty: 'Expert' },
    { difficulty: 4 },
    { rating: -0.1 },
    { rating: 5.1 },
    { rating: '5' },
    { imageUrl: 'http://example.test/food.jpg' },
    { unexpectedField: true },
  ];

  for (const [index, invalidFields] of cases.entries()) {
    await assertFails(
      setDoc(
        doc(admin, `recipes/invalid-${index}`),
        newRecipe(`invalid-${index}`, 'moderator', invalidFields),
      ),
    );
  }

  const missingCategory = newRecipe('missing-category', 'moderator');
  delete missingCategory.category;
  await assertFails(
    setDoc(doc(admin, 'recipes/missing-category'), missingCategory),
  );

  await assertSucceeds(
    setDoc(
      doc(admin, 'recipes/valid-boundary'),
      newRecipe('valid-boundary', 'moderator', {
        rating: 0,
        servings: 1,
        prepMinutes: 0,
        cookMinutes: 0,
      }),
    ),
  );
});

test('valid app-shaped recipe lists remain accepted within the documented limit', async () => {
  const admin = databaseFor('moderator', { admin: true });
  const ingredients = Array.from({ length: 10 }, (_, index) => `Ingredient ${index + 1}`);
  const instructions = Array.from({ length: 10 }, (_, index) => `Step ${index + 1}.`);

  await assertSucceeds(
    setDoc(
      doc(admin, 'recipes/valid-lists'),
      newRecipe('valid-lists', 'moderator', { ingredients, instructions }),
    ),
  );
});
