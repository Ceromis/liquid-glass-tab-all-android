import 'package:liquid_glass_tab_all_android/liquid_glass_tab_all_android.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<int>> mount(
  WidgetTester tester, {
  bool rtl = false,
  int initial = 0,
}) async {
  var index = initial;
  final calls = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: StatefulBuilder(
          builder: (context, update) => Scaffold(
            bottomNavigationBar: GlassNavBar(
              enableTilt: false,
              items: [
                for (var i = 0; i < 4; i++)
                  GlassNavItem(
                    icon: Icons.star,
                    label: 'Tab $i',
                    selected: index == i,
                    onTap: () {
                      calls.add(i);
                      update(() => index = i);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return calls;
}

void main() {
  for (final rtl in [false, true]) {
    testWidgets('drag selects only on release, rtl=$rtl', (tester) async {
      final calls = await mount(tester, rtl: rtl);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Tab 0')),
      );
      await tester.pumpAndSettle();
      await finger.moveTo(tester.getCenter(find.text('Tab 1')));
      await finger.moveTo(tester.getCenter(find.text('Tab 2')));
      await tester.pump();
      expect(calls, isEmpty);
      await finger.up();
      await tester.pumpAndSettle();
      expect(calls, [2]);
    });
  }

  testWidgets('remote drag glides from selected tab, cancel restores it', (
    tester,
  ) async {
    final calls = await mount(tester, initial: 3);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Tab 0')),
    );
    await tester.pumpAndSettle();
    final light = find.byKey(const ValueKey('glass-drop-light'));
    double x() {
      final dynamic painter = tester.widget<CustomPaint>(light).painter;
      return (painter.drop as Rect).center.dx;
    }

    final right = x();
    await finger.moveBy(const Offset(36, 0));
    await tester.pump();
    expect(x(), closeTo(right, 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(x(), lessThan(right));
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    expect(x(), greaterThan(right - 1));
  });

  testWidgets('item taps select exactly once', (tester) async {
    final calls = await mount(tester);
    await tester.tap(find.text('Tab 2'));
    await tester.pumpAndSettle();
    expect(calls, [2]);
  });
}
