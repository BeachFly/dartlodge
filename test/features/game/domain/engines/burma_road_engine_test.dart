import 'package:flutter_test/flutter_test.dart';
import 'package:dart_lodge/core/utils/constants.dart';
import 'package:dart_lodge/features/game/domain/engines/base_game_engine.dart';
import 'package:dart_lodge/features/game/domain/engines/burma_road_engine.dart';
import 'package:dart_lodge/features/game/domain/entities/game_event.dart';
import 'package:dart_lodge/features/game/domain/models/game_config.dart';
import 'package:dart_lodge/features/game/domain/models/game_state.dart';

int _sequence = 0;

GameEvent _event(String type, Map<String, dynamic> payload) {
  _sequence++;
  return GameEvent(
    eventId: 'event-$_sequence',
    gameId: 'game-1',
    eventType: type,
    localSequence: _sequence,
    occurredAt: DateTime.utc(2024, 1, 1),
    payload: payload,
    synced: false,
    actorId: 'test',
    source: EventSource.client,
  );
}

GameState _state({
  List<String> targets = const ['20'],
  int startingScore = 40,
  List<CompetitorState>? competitors,
  int currentTurnIndex = 0,
  int dartsThrownInTurn = 0,
  bool turnActive = false,
}) => GameState(
  gameId: 'game-1',
  gameType: GameType.burmaRoad,
  competitors:
      competitors ??
      [
        CompetitorState(
          competitorId: 'c1',
          name: 'Player 1',
          playerIds: const ['p1'],
          score: startingScore,
          startingScore: startingScore,
        ),
      ],
  currentTurnIndex: currentTurnIndex,
  dartsThrownInTurn: dartsThrownInTurn,
  isComplete: false,
  status: GameEngineStatus.inProgress,
  turnActive: turnActive,
  burmaRoadTargets: targets,
);

GameState _throw(
  BurmaRoadEngine engine,
  GameState state, {
  required int segment,
  required int multiplier,
}) => engine
    .apply(
      state,
      _event('DartThrown', {
        'competitor_id': state.competitors[state.currentTurnIndex].competitorId,
        'segment': segment,
        'multiplier': multiplier,
        'score': segment * multiplier,
      }),
    )
    .state;

GameState _startTurn(
  BurmaRoadEngine engine,
  GameState state,
  String competitorId,
) => engine
    .apply(state, _event('TurnStarted', {'competitor_id': competitorId}))
    .state;

EngineResult _endTurn(
  BurmaRoadEngine engine,
  GameState state,
  String competitorId,
) => engine.apply(
  state,
  _event('TurnEnded', {'competitor_id': competitorId, 'reason': 'normal'}),
);

void main() {
  late BurmaRoadEngine engine;

  setUp(() {
    _sequence = 0;
    engine = const BurmaRoadEngine();
  });

  test('builds the default Burma Road target sequence', () {
    final targets = GameConfig.burmaRoad().maybeMap(
      burmaRoad: (config) => buildBurmaRoadTargets(
        direction: config.direction,
        numbers: config.numbers,
        includeDoubles: config.includeDoubles,
        includeTriples: config.includeTriples,
        includeThreeInABed: config.includeThreeInABed,
        includeBull: config.includeBull,
      ),
      orElse: () => throw StateError('Expected a Burma Road config'),
    );

    expect(targets, [
      '20',
      '19',
      'DOUBLE',
      '18',
      '17',
      'TRIPLE',
      '16',
      '15',
      'BULL',
      '14',
      '13',
      '3 IN A BED',
    ]);

    expect(
      buildBurmaRoadTargets(
        direction: 'bottomUp',
        numbers: const [1, 20, 12],
        includeDoubles: false,
        includeTriples: false,
        includeThreeInABed: false,
        includeBull: false,
      ),
      ['1', '12', '20'],
    );
  });

  test('scores a matching target and advances on TurnEnded', () {
    var state = _startTurn(engine, _state(targets: const ['20', '19']), 'c1');
    state = _throw(engine, state, segment: 20, multiplier: 3);

    final result = _endTurn(engine, state, 'c1');

    expect(result.state.competitors.single.score, 100);
    expect(result.state.competitors.single.practiceRound, 2);
    expect(result.state.isComplete, isFalse);
  });

  test(
    'halves the accumulated score, rounding down, when the target is missed',
    () {
      var state = _startTurn(
        engine,
        _state(targets: const ['20', '19'], startingScore: 41),
        'c1',
      );
      for (var dart = 0; dart < 3; dart++) {
        state = _throw(engine, state, segment: 0, multiplier: 1);
      }

      final result = _endTurn(engine, state, 'c1');

      expect(result.state.competitors.single.score, 20);
      expect(result.state.competitors.single.practiceRound, 2);
    },
  );

  test('3 in a bed requires all three darts on the same number', () {
    var successful = _startTurn(
      engine,
      _state(targets: const ['3 IN A BED']),
      'c1',
    );
    successful = _throw(engine, successful, segment: 20, multiplier: 1);
    successful = _throw(engine, successful, segment: 20, multiplier: 2);
    successful = _throw(engine, successful, segment: 20, multiplier: 3);
    expect(
      successful.competitors.single.score,
      40,
      reason: 'Bed darts do not score before the complete visit is known.',
    );

    final completed = _endTurn(engine, successful, 'c1');
    expect(completed.state.isComplete, isTrue);
    expect(completed.state.winnerCompetitorId, 'c1');
    expect(completed.state.competitors.single.score, 160);
    expect(completed.state.competitors.single.practiceSuccesses, 3);

    var partial = _startTurn(
      engine,
      _state(targets: const ['3 IN A BED', '20']),
      'c1',
    );
    partial = _throw(engine, partial, segment: 20, multiplier: 1);
    partial = _throw(engine, partial, segment: 20, multiplier: 1);
    partial = _throw(engine, partial, segment: 19, multiplier: 1);

    final missed = _endTurn(engine, partial, 'c1');
    expect(missed.state.isComplete, isFalse);
    expect(missed.state.competitors.single.practiceRound, 2);
    expect(missed.state.competitors.single.score, 20);
    expect(missed.state.competitors.single.practiceSuccesses, 0);
  });

  test('3 in a bed accepts three bulls, including mixed single and double', () {
    var state = _startTurn(
      engine,
      _state(targets: const ['3 IN A BED']),
      'c1',
    );
    state = _throw(engine, state, segment: 25, multiplier: 1);
    state = _throw(engine, state, segment: 25, multiplier: 2);
    state = _throw(engine, state, segment: 25, multiplier: 1);

    final result = _endTurn(engine, state, 'c1');

    expect(result.state.isComplete, isTrue);
    expect(result.state.winnerCompetitorId, 'c1');
    expect(result.state.competitors.single.score, 140);
  });

  test('a tied final score completes as a draw', () {
    final competitors = [
      for (final id in ['c1', 'c2'])
        CompetitorState(
          competitorId: id,
          name: 'Player $id',
          playerIds: ['p_$id'],
          score: 40,
          startingScore: 40,
        ),
    ];

    var state = _startTurn(engine, _state(competitors: competitors), 'c1');
    for (var dart = 0; dart < 3; dart++) {
      state = _throw(engine, state, segment: 20, multiplier: 1);
    }
    state = _endTurn(engine, state, 'c1').state;

    state = _startTurn(engine, state, 'c2');
    for (var dart = 0; dart < 3; dart++) {
      state = _throw(engine, state, segment: 20, multiplier: 1);
    }
    final result = _endTurn(engine, state, 'c2');

    expect(result.outcome, LegOutcome.gameCompleted);
    expect(result.state.isComplete, isTrue);
    expect(result.state.winnerCompetitorId, isNull);
    expect(result.winnerCompetitorId, isNull);
  });
}
