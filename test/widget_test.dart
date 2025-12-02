import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_articals/main.dart';

void main() {
  testWidgets('App loads and shows LoginScreen', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const MyApp());

    // The LoginScreen should show the title "News Articles"
    expect(find.text('News Articles'), findsOneWidget);

    // Ensure username and password TextFields exist
    expect(find.byType(TextField), findsNWidgets(2));

    // Ensure Login button exists
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('User can type username and password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Find the username/password fields
    final usernameField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Username',
    );

    final passwordField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Password',
    );

    // Type into the fields
    await tester.enterText(usernameField, 'testuser');
    await tester.enterText(passwordField, '12345');
    await tester.pump();

    // Validate input
    expect(find.text('testuser'), findsOneWidget);
    expect(find.text('12345'), findsOneWidget);
  });

  testWidgets('Login button is enabled and clickable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Find login button
    final loginButton = find.text('Login');

    expect(loginButton, findsOneWidget);

    // Tap login button
    await tester.tap(loginButton);
    await tester.pump(); // Start animation

    // No error means success
  });
}
