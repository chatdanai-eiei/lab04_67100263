import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab04_navigation/screens/add_screen.dart';
import 'package:lab04_navigation/screens/home_screen.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
}

Future<void> addTask(WidgetTester tester, String text) async {
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextField), text);

  await tester.testTextInput.receiveAction(TextInputAction.done);

  await tester.pumpAndSettle();
}

void setLifecycle(WidgetTester tester, List<AppLifecycleState> states) {
  for (final s in states) {
    // ignore: invalid_use_of_protected_member
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

void main() {
  testWidgets('Start: Home shows Lab L4 and sample task', (tester) async {
    await pumpApp(tester);

    expect(find.textContaining('Lab L4'), findsOneWidget);

    expect(find.text('Read T4 notes'), findsOneWidget);
  });

  testWidgets('Normal: Add Lab report', (tester) async {
    await pumpApp(tester);

    await addTask(tester, 'Lab report');

    expect(find.byType(AddScreen), findsNothing);
    expect(find.text('Lab report'), findsOneWidget);
    expect(find.text('Open'), findsNWidgets(2));
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('Boundary: Empty spaces stay on Add', (tester) async {
    await pumpApp(tester);

    await addTask(tester, '   ');

    expect(find.byType(AddScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('Failure: Back from Add keeps list', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AddScreen), findsNothing);
    expect(find.byType(ListTile), findsOneWidget);

    expect(find.text('Read T4 notes'), findsOneWidget);
  });

  testWidgets('Normal: Mark task done', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Read T4 notes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark done'));
    await tester.pumpAndSettle();

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Open'), findsNothing);
  });

  testWidgets('Failure: Back from Detail keeps task Open', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Read T4 notes'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
  });

  testWidgets('Lifecycle: initState paused dispose', (tester) async {
    final log = <String>[];
    final original = debugPrint;

    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        log.add(message);
      }
    };

    try {
      setLifecycle(tester, [AppLifecycleState.resumed]);

      await pumpApp(tester);

      await tester.tap(find.text('Read T4 notes'));
      await tester.pumpAndSettle();

      setLifecycle(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);

      setLifecycle(tester, [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);

      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
    } finally {
      debugPrint = original;
    }

    expect(
      log
          .where((m) => m.startsWith('Detail:') || m.startsWith('App:'))
          .toList(),
      ['Detail: initState', 'App: paused', 'Detail: dispose'],
    );
  });
}
