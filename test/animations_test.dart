import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prog_lab13/demos/explicit_demo.dart';
import 'package:mobile_prog_lab13/demos/implicit_demo.dart';
import 'package:mobile_prog_lab13/demos/staggered_demo.dart';
import 'package:mobile_prog_lab13/demos/animated_list_demo.dart';
import 'package:mobile_prog_lab13/demos/custom_demo.dart';
import 'package:mobile_prog_lab13/demos/hero_demo.dart';
import 'package:mobile_prog_lab13/widgets/ring_painter.dart';
import 'package:mobile_prog_lab13/widgets/wave_painter.dart';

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

   testWidgets('AnimatedListDemo adds Item 4 and deletes it', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    final item4Tile = find.ancestor(
      of: find.text('Item 4'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: item4Tile, matching: find.byIcon(Icons.delete)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
  });
  testWidgets('HeroDemo opens detail screen with box-0 app bar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.byType(Hero).first);
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  // --- Part 5 tests (T20) ---
  test('RingPainter.shouldRepaint compares progress', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo pumps for 1 second and contains WavePainter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    final hasWavePainter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .any((cp) => cp.painter is WavePainter);
    expect(hasWavePainter, isTrue);
  });

}