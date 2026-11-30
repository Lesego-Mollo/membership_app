import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membership_app/app.dart';
import 'package:membership_app/data/datasources/asset_data_source.dart';
import 'package:membership_app/data/datasources/local_store.dart';
import 'package:membership_app/data/repositories/membership_repository_impl.dart';
import 'package:membership_app/data/repositories/user_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Builds the real app on top of fresh fake storage.
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    // rootBundle remembers files between tests; clear it so each test
    // loads the JSON fresh.
    rootBundle.clear();
    final prefs = await SharedPreferences.getInstance();
    final assets = AssetDataSource(rootBundle);

    await tester.pumpWidget(
      MembershipApp(
        userRepository: UserRepositoryImpl(
          assets: assets,
          store: LocalStore(prefs),
        ),
        membershipRepository: MembershipRepositoryImpl(assets: assets),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester, String email) async {
    await tester.enterText(find.byKey(const Key('signInEmailField')), email);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  testWidgets('unknown email shows an error and stays on sign-in', (
    tester,
  ) async {
    await pumpApp(tester);

    await signIn(tester, 'nobody@example.com');

    expect(find.textContaining('No account found'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('a Starter user sees Starter features on Home', (tester) async {
    await pumpApp(tester);

    await signIn(tester, 'naledi.mokoena@example.com');

    expect(find.text('Welcome, Naledi Mokoena'), findsOneWidget);
    expect(find.text('Starter Guides'), findsOneWidget);
  });

  testWidgets('a Premium user sees the highest tier message', (tester) async {
    await pumpApp(tester);
    await signIn(tester, 'aisha.jacobs@example.com');

    await tester.tap(find.text('Upgrade'));
    await tester.pumpAndSettle();

    expect(find.text("You're on our highest tier"), findsOneWidget);
  });

  testWidgets('confirming an upgrade updates the Membership tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester, 'naledi.mokoena@example.com');

    await tester.tap(find.text('Upgrade'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upgrade to Plus'));
    await tester.pumpAndSettle();
    // The confirmation dialog's button.
    await tester.tap(find.widgetWithText(FilledButton, 'Upgrade'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Membership'));
    await tester.pumpAndSettle();
    expect(find.text('Plus'), findsOneWidget);
    expect(find.text('Member Offers'), findsWidgets);
  });

  testWidgets('a new user can sign up and sees their chosen tier', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('signUpNameField')),
      'Lesego Test',
    );
    await tester.enterText(
      find.byKey(const Key('signUpEmailField')),
      'lesego@example.com',
    );
    await tester.tap(find.byKey(const Key('signUpMembershipField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Premium').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Lesego Test'), findsOneWidget);
    expect(find.text('Priority Support'), findsOneWidget);
  });

  testWidgets('deleting a profile returns to sign-in and blocks that email', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester, 'thabo.dlamini@example.com');

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await signIn(tester, 'thabo.dlamini@example.com');
    expect(find.textContaining('No account found'), findsOneWidget);
  });
}
