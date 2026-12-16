import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dishdiary/features/admin/admin_screens.dart';
import 'package:dishdiary/models/user_model.dart';

void main() {
  testWidgets('admin user list does not trust stored profile roles', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminUsersScreen(
          verifiedAdminUid: 'current-admin',
          users: const [
            UserModel(
              uid: 'current-admin',
              name: 'Current Admin',
              email: 'admin@example.test',
              role: 'user',
            ),
            UserModel(
              uid: 'forged-admin',
              name: 'Forged Admin',
              email: 'member@example.test',
              role: 'admin',
            ),
          ],
        ),
      ),
    );

    expect(find.text('Admin (verified)'), findsOneWidget);
    expect(find.text('Unverified'), findsOneWidget);
  });
}
