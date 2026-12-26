import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_personal/app/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders login screen by default', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(
        child: LmsApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Learning Management System'), findsOneWidget);
    expect(find.text('Sign In'), findsNWidgets(2));
  });
}
