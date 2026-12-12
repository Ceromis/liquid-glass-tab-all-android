import 'package:liquid_glass_tab_all_android_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('gallery navigation changes the active page', (tester) async {
    await tester.pumpWidget(const Gallery());
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Switch theme'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });
}
