// Regression tests for #322: in ATC Doubles Only mode the S-N and T-N
// cells must reject taps in addition to rendering dimmed. Prior to the
// fix the dim was purely cosmetic — taps still fired onDartThrown and
// silently wasted a dart because the engine accepted the throw but did
// not advance the target.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dart_lodge/core/settings/simplified_input_provider.dart';
import 'package:dart_lodge/core/utils/app_colors.dart';
import 'package:dart_lodge/core/utils/app_text_styles.dart';
import 'package:dart_lodge/core/utils/app_theme.dart';
import 'package:dart_lodge/core/utils/constants.dart';
import 'package:dart_lodge/features/game/presentation/widgets/dart_input_grid_widget.dart';
import 'package:dart_lodge/features/game/presentation/widgets/manual_scoring_input.dart';
import 'package:dart_lodge/features/game/presentation/widgets/practice_input_buttons_widget.dart';
import 'package:dart_lodge/features/game/presentation/widgets/simplified_dart_input_grid_widget.dart';
import 'package:dart_lodge/l10n/gen/app_localizations.dart';

/// Overrides the simplified keypad preference without touching SharedPreferences.
class _FakeSimplifiedInputEnabled extends SimplifiedInputEnabled {
  _FakeSimplifiedInputEnabled(this.value);

  final bool value;

  @override
  Future<bool> build() async => value;
}

ThemeData _materialUiLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.primary,
      primaryFixed: AppColors.primaryFixed,
      onPrimaryFixed: AppColors.onPrimaryFixed,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
      onSurfaceVariant: AppColors.onSurfaceVariant,
    ),
    textTheme: TextTheme(
      titleMedium: AppTextStyles.titleMedium,
      labelMedium: AppTextStyles.labelMedium,
      labelSmall: AppTextStyles.labelSmall,
    ),
  );
}

Widget _wrap(Widget child, {bool? simplified}) {
  return ProviderScope(
    overrides: [
      if (simplified != null)
        simplifiedInputEnabledProvider
            .overrideWith(() => _FakeSimplifiedInputEnabled(simplified)),
    ],
    child: MaterialApp(
      theme: _materialUiLightTheme(),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
      builder: (context, child) => flutter_material.Theme(
        data: AppTheme.light(),
        child: child ?? const flutter_material.SizedBox.shrink(),
      ),
    ),
  );
}

Future<void> _flushFontUpdates(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

void main() {
  group('PracticeInputButtonsWidget — ATC Doubles Only (#322)', () {
    testWidgets('S-N tap is rejected when doublesOnly is true',
        (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.aroundTheClock,
        currentTarget: 5,
        doublesOnly: true,
        enabled: true,
        onDartThrown: thrown.add,
      )));

      await tester.tap(find.text('S-5'), warnIfMissed: false);
      await tester.pump();
      expect(thrown, isEmpty,
          reason: 'S-5 is dimmed in Doubles Only — tap should be ignored');
    });

    testWidgets('T-N tap is rejected when doublesOnly is true',
        (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.aroundTheClock,
        currentTarget: 5,
        doublesOnly: true,
        enabled: true,
        onDartThrown: thrown.add,
      )));

      await tester.tap(find.text('T-5'), warnIfMissed: false);
      await tester.pump();
      expect(thrown, isEmpty,
          reason: 'T-5 is dimmed in Doubles Only — tap should be ignored');
    });

    testWidgets('D-N and MISS still fire in Doubles Only', (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.aroundTheClock,
        currentTarget: 5,
        doublesOnly: true,
        enabled: true,
        onDartThrown: thrown.add,
      )));

      await tester.tap(find.text('D-5'));
      await tester.pump();
      await tester.tap(find.text('MISS'));
      await tester.pump();
      expect(thrown, ['D5', 'MISS']);
    });

    testWidgets('S-N and T-N fire when doublesOnly is false (standard ATC)',
        (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.aroundTheClock,
        currentTarget: 5,
        doublesOnly: false,
        enabled: true,
        onDartThrown: thrown.add,
      )));

      await tester.tap(find.text('S-5'));
      await tester.pump();
      await tester.tap(find.text('T-5'));
      await tester.pump();
      expect(thrown, ['5', 'T5']);
    });
  });

  group('PracticeInputButtonsWidget — Burma Road target input', () {
    testWidgets('numbered target offers only its S/D/T and MISS',
        (tester) async {
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.burmaRoad,
        burmaRoadTarget: '19',
        currentTarget: 19,
        enabled: true,
        onDartThrown: (_) {},
      )));

      expect(find.text('MISS'), findsOneWidget);
      expect(find.text('S-19'), findsOneWidget);
      expect(find.text('D-19'), findsOneWidget);
      expect(find.text('T-19'), findsOneWidget);
      expect(find.text('S-20'), findsNothing);
      expect(find.byType(DartInputGridWidget), findsNothing);
      await _flushFontUpdates(tester);
    });

    testWidgets('Double target offers every double, DB, and MISS only',
        (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.burmaRoad,
        burmaRoadTarget: 'DOUBLE',
        currentTarget: null,
        enabled: true,
        fullBoard: true,
        onDartThrown: thrown.add,
      )));

      expect(find.text('20'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('50 BULL'), findsOneWidget);
      expect(find.text('S'), findsNothing);
      expect(find.text('T'), findsNothing);

      await tester.tap(find.text('20'));
      await tester.tap(find.text('50 BULL'));
      await tester.pumpAndSettle();
      expect(thrown, ['D20', 'DB']);
      await _flushFontUpdates(tester);
    });

    testWidgets('Triple target offers every triple, no bull, and MISS',
        (tester) async {
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.burmaRoad,
        burmaRoadTarget: 'TRIPLE',
        currentTarget: null,
        enabled: true,
        onDartThrown: (_) {},
      )));

      expect(find.text('20'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('MISS'), findsOneWidget);
      expect(find.text('D'), findsNothing);
      expect(find.text('50 BULL'), findsNothing);
      expect(find.text('25'), findsNothing);
      await _flushFontUpdates(tester);
    });

    testWidgets('Bull target offers only both bulls and MISS',
        (tester) async {
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.burmaRoad,
        burmaRoadTarget: 'BULL',
        currentTarget: null,
        enabled: true,
        fullBoard: true,
        onDartThrown: (_) {},
      )));

      expect(find.text('SB'), findsOneWidget);
      expect(find.text('DB'), findsOneWidget);
      expect(find.text('MISS'), findsOneWidget);
      expect(find.bySemanticsLabel('Single 1'), findsNothing);
      await _flushFontUpdates(tester);
    });

    testWidgets('3 in a Bed offers the full board including both bulls',
        (tester) async {
      await tester.pumpWidget(_wrap(
        PracticeInputButtonsWidget(
          gameType: GameType.burmaRoad,
          burmaRoadTarget: '3 IN A BED',
          currentTarget: null,
          enabled: true,
          onDartThrown: (_) {},
        ),
        simplified: false,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(ManualScoringInput), findsOneWidget);
      expect(find.byType(DartInputGridWidget), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
      await _flushFontUpdates(tester);
    });
  });

  // #500 / #799: camera-first sheets offer the FULL board picker for ATC,
  // Shanghai, and Bob's 27, so a false-positive advance can be corrected to
  // the segment actually thrown and a missed dart is not forced to MISS.
  group('PracticeInputButtonsWidget — fullBoard picker (#500, #799)', () {
    for (final gameType in [
      GameType.aroundTheClock,
      GameType.shanghai,
      GameType.bobs27,
    ]) {
      testWidgets('$gameType fullBoard shows the full grid, not the bar',
          (tester) async {
        final thrown = <String>[];
        await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
          gameType: gameType,
          currentTarget: 19, // live (advanced) target
          enabled: true,
          fullBoard: true,
          onDartThrown: thrown.add,
        )));

        // The full board picker replaces the restricted target bar entirely.
        expect(find.byType(DartInputGridWidget), findsOneWidget);
        expect(find.text('D-19'), findsNothing);

        // Single Bull (text '25') is a segment the restricted ATC/Bob's bars
        // never offer — tapping it proves the full picker is wired through.
        await tester.tap(find.text('25'));
        await tester.pump();
        expect(thrown, ['SB']);
      });
    }

    testWidgets('fullBoard overrides doublesOnly (full grid, not the bar)',
        (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.aroundTheClock,
        currentTarget: 19,
        doublesOnly: true, // would dim/disable S & T on the bar (#322)
        enabled: true,
        fullBoard: true,
        onDartThrown: thrown.add,
      )));

      // The full grid is shown regardless of doublesOnly; a single fires.
      expect(find.byType(DartInputGridWidget), findsOneWidget);
      expect(find.text('S-19'), findsNothing);
      await tester.tap(find.text('25')); // Single Bull
      await tester.pump();
      expect(thrown, ['SB']);
    });

    testWidgets('manual ATC entry keeps the target-scoped bar',
        (tester) async {
      final thrown = <String>[];
      await tester.pumpWidget(_wrap(PracticeInputButtonsWidget(
        gameType: GameType.aroundTheClock,
        currentTarget: 19,
        enabled: true,
        onDartThrown: thrown.add,
      )));

      // The restricted bar shows S-19; the full grid never would.
      expect(find.text('S-19'), findsOneWidget);
      expect(find.bySemanticsLabel('Single 1'), findsNothing);
    });

  });

  // #799: every full-board picker follows the Simplified scoring keypad
  // setting; the target-scoped bars are not keypads and never change.
  group('PracticeInputButtonsWidget — simplified keypad setting (#799)', () {
    testWidgets('fullBoard renders the simplified keypad when the setting is on',
        (tester) async {
      await tester.pumpWidget(_wrap(
        PracticeInputButtonsWidget(
          gameType: GameType.aroundTheClock,
          currentTarget: 5,
          enabled: true,
          fullBoard: true,
          onDartThrown: (_) {},
        ),
        simplified: true,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(SimplifiedDartInputGridWidget), findsOneWidget);
      expect(find.byType(DartInputGridWidget), findsNothing);
    });

    for (final gameType in [GameType.catch40, GameType.checkoutPractice]) {
      testWidgets('$gameType live entry follows the setting', (tester) async {
        await tester.pumpWidget(_wrap(
          PracticeInputButtonsWidget(
            gameType: gameType,
            currentTarget: 40,
            enabled: true,
            onDartThrown: (_) {},
          ),
          simplified: true,
        ));
        await tester.pumpAndSettle();

        expect(find.byType(SimplifiedDartInputGridWidget), findsOneWidget);
      });
    }

    for (final gameType in [
      GameType.aroundTheClock,
      GameType.shanghai,
      GameType.bobs27,
    ]) {
      testWidgets('$gameType manual entry keeps its bar with the setting on',
          (tester) async {
        await tester.pumpWidget(_wrap(
          PracticeInputButtonsWidget(
            gameType: gameType,
            currentTarget: 5,
            enabled: true,
            onDartThrown: (_) {},
          ),
          simplified: true,
        ));
        await tester.pumpAndSettle();

        expect(find.byType(SimplifiedDartInputGridWidget), findsNothing);
        expect(find.byType(DartInputGridWidget), findsNothing);
        expect(find.text('MISS'), findsOneWidget);
      });
    }
  });
}
