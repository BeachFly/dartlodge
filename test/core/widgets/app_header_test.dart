import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dart_lodge/core/widgets/app_header.dart';
import 'package:dart_lodge/core/utils/app_theme.dart';

/// #599: AppHeader shows the brand logo by default, but a page title when
/// [title] is provided (so Statistics reads as a titled destination).
void main() {
  Widget wrap(Widget child) =>
      MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child));

  Future<void> flushFontUpdates(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }

  testWidgets('shows the Double Bull logo when no title is given', (tester) async {
    await tester.pumpWidget(wrap(const AppHeader()));
    expect(find.text('DOUBLE BULL'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppHeader),
        matching: find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.size == const Size(36, 30),
        ),
      ),
      findsOneWidget,
    );
    await flushFontUpdates(tester);
  });

  testWidgets('shows the page title instead of the logo when title is given',
      (tester) async {
    await tester.pumpWidget(wrap(const AppHeader(title: 'Statistics')));
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('DOUBLE BULL'), findsNothing);
    await flushFontUpdates(tester);
  });

  testWidgets('wordmark uses accessible green and is slightly larger',
      (tester) async {
    await tester.pumpWidget(wrap(const AppHeader()));
    final context = tester.element(find.byType(AppHeader));
    final cs = Theme.of(context).colorScheme;

    final textWidget = tester.widget<Text>(find.descendant(
      of: find.byType(AppHeader),
      matching: find.byType(Text),
    ));
    final root = textWidget.textSpan! as TextSpan;
    final spans = root.children!.cast<TextSpan>();

    expect(spans.map((s) => s.text).toList(), ['DOUBLE ', 'BULL']);
    expect(textWidget.semanticsLabel, 'Double Bull');
    expect(spans[0].style!.color, AppTheme.accentForeground(context));
    expect(spans[1].style!.color, cs.onSurface);
    expect(spans[0].style!.color, isNot(spans[1].style!.color));
    expect(textWidget.style!.fontSize, 30);
    await flushFontUpdates(tester);
  });
}
