import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dart_lodge/core/settings/simplified_input_provider.dart';
import 'package:dart_lodge/core/utils/app_text_styles.dart';
import 'package:dart_lodge/core/utils/constants.dart';
import 'package:dart_lodge/features/game/domain/models/game_config.dart';
import 'package:dart_lodge/features/game/domain/models/game_result.dart';
import 'package:dart_lodge/features/game/presentation/pages/game_config_page.dart';
import 'package:dart_lodge/features/game/presentation/widgets/dart_input_grid_widget.dart';
import 'package:dart_lodge/features/game/presentation/widgets/practice_input_buttons_widget.dart';
import 'package:dart_lodge/features/statistics/presentation/widgets/practice_summary_widget.dart';
import 'package:dart_lodge/l10n/gen/app_localizations.dart';
import 'package:dart_lodge/l10n/supported_locales.dart';

class _SimplifiedInputDisabled extends SimplifiedInputEnabled {
  @override
  Future<bool> build() async => false;
}

Widget _wrap(Widget child) => ProviderScope(
  overrides: [
    simplifiedInputEnabledProvider.overrideWith(
      () => _SimplifiedInputDisabled(),
    ),
  ],
  child: MaterialApp(
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: kSupportedLocales,
    home: Scaffold(body: child),
  ),
);

Future<void> _flushFontUpdates(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

void main() {
  setUpAll(() async {
    final fonts = <String, String>{
      AppTextStyles.segmentButton.fontFamily!:
          'assets/fonts/google_fonts/Inter-SemiBold.ttf',
      AppTextStyles.headlineLarge.fontFamily!:
          'assets/fonts/google_fonts/SpaceGrotesk-Bold.ttf',
    };
    for (final entry in fonts.entries) {
      final bytes = File(entry.value).readAsBytesSync();
      await (FontLoader(
        entry.key,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  testWidgets('manual Burma Road entry uses the full scoring grid', (
    tester,
  ) async {
    final thrown = <String>[];
    await tester.pumpWidget(
      _wrap(
        PracticeInputButtonsWidget(
          gameType: GameType.burmaRoad,
          currentTarget: 20,
          burmaRoadTarget: '3 IN A BED',
          enabled: true,
          onDartThrown: thrown.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DartInputGridWidget), findsOneWidget);
    await tester.tap(find.text('50'));
    await tester.pump();
    expect(thrown, ['DB']);
    await _flushFontUpdates(tester);
  });

  testWidgets(
    'config exposes all 20 numbers and keeps default targets selected',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showModalBottomSheet<GameConfig>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const GameConfigPanel(
                    initialConfig: GameConfig.burmaRoad(),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final defaultTargets = GameConfig.burmaRoad().maybeMap(
        burmaRoad: (config) => config.numbers,
        orElse: () => <int>[],
      );
      for (var number = 1; number <= 20; number++) {
        final chip = tester.widget<FilterChip>(
          find.widgetWithText(FilterChip, '$number'),
        );
        expect(chip.selected, defaultTargets.contains(number));
      }
      expect(find.text('HIGH TO LOW'), findsOneWidget);
      expect(find.text('LOW TO HIGH'), findsOneWidget);
    },
  );

  testWidgets('a tied Burma Road summary identifies the draw', (tester) async {
    await tester.pumpWidget(
      _wrap(
        SingleChildScrollView(
          child: const PracticeSummaryWidget(
            result: GameResult.burmaRoad(
              competitors: [
                BurmaRoadCompetitorResult(
                  competitorId: 'c1',
                  competitorName: 'Alice',
                  finalScore: 80,
                  hits: 12,
                  roundsPlayed: 12,
                ),
                BurmaRoadCompetitorResult(
                  competitorId: 'c2',
                  competitorName: 'Bob',
                  finalScore: 80,
                  hits: 12,
                  roundsPlayed: 12,
                ),
              ],
              winnerCompetitorId: null,
              totalRounds: 12,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NO WINNER'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('WINNER'), findsNothing);
    await _flushFontUpdates(tester);
  });
}
