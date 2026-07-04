import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:helper_app/main.dart';
import 'package:helper_app/core/providers/auth_provider.dart';

void main() {
  // Override Firebase-backed providers so the test runs without a live Firebase
  // project. authStateProvider returns null (unauthenticated); userRoleProvider
  // returns null (no role). The router should redirect unauthenticated users to
  // the login screen.
  final testOverrides = [
    authStateProvider.overrideWith((ref) => Stream.value(null)),
    userRoleProvider.overrideWith((ref) => Stream.value(null)),
  ];

  testWidgets('Unauthenticated user sees login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides,
        child: const HelperApp(),
      ),
    );

    // Allow the router redirect + first frame to settle.
    await tester.pumpAndSettle();

    // The login screen renders both a "Sign In" heading and a "Sign In" button.
    expect(find.text('Sign In'), findsWidgets);
  });

  testWidgets('Login screen has email and password fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides,
        child: const HelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Create an Account'), findsOneWidget);
  });
}
