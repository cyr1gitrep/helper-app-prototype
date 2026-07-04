import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:helper_app/main.dart';

void main() {
  testWidgets('HelperApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: HelperApp()));

    // Verify that the login screen is loaded and shows 'Sign In' (as title and button)
    expect(find.text('Sign In'), findsNWidgets(2));
  });
}
