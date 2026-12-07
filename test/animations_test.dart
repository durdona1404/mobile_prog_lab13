import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';

void main() {
  // T7 Test 1
  testWidgets('ImplicitDemo animates container width from 100 to 220',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midWidth = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(midWidth, greaterThan(100));
    expect(midWidth, lessThan(220));

    await tester.pumpAndSettle();
    final endWidth = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(endWidth, 220);
  });

  // T7 Test 2
  testWidgets('AnimatedOpacity FadeTransition reaches 1.0 after tap',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1.0);
  });

  // T11 Test 1
  testWidgets('ExplicitDemo shows 50% halfway through Forward', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50%'), findsOneWidget);
  });

  // T11 Test 2
  testWidgets('StaggeredDemo container grows to 200 wide', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final containerSize = tester.getSize(
      find.descendant(
        of: find.byType(Opacity),
        matching: find.byType(Container),
      ),
    );
    expect(containerSize.width, 200);
  });
}