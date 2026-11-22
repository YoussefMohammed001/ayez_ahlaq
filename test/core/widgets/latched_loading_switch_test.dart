import 'package:ayez_ahlaq/core/widgets/latched_loading_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(bool waiting) => MaterialApp(
  home: LatchedLoadingSwitch(
    waiting: waiting,
    placeholder: const Text('placeholder'),
    child: const Text('content'),
  ),
);

void main() {
  testWidgets('shows the placeholder while waiting', (tester) async {
    await tester.pumpWidget(_app(true));

    expect(find.text('placeholder'), findsOneWidget);
    expect(find.text('content'), findsNothing);
  });

  testWidgets('shows the content once loading finished', (tester) async {
    await tester.pumpWidget(_app(true));
    await tester.pumpWidget(_app(false));

    expect(find.text('content'), findsOneWidget);
    expect(find.text('placeholder'), findsNothing);
  });

  testWidgets('a refresh after that never brings the placeholder back', (
    tester,
  ) async {
    await tester.pumpWidget(_app(true));
    await tester.pumpWidget(_app(false));
    await tester.pumpWidget(_app(true));

    expect(find.text('content'), findsOneWidget);
    expect(find.text('placeholder'), findsNothing);
  });
}
