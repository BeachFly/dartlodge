import 'package:flutter_test/flutter_test.dart';

import 'package:dart_lodge/core/utils/constants.dart';
import 'package:dart_lodge/features/game/domain/entities/competitor.dart';
import 'package:dart_lodge/features/game/domain/entities/game.dart';
import 'package:dart_lodge/features/game/domain/entities/game_event.dart';
import 'package:dart_lodge/features/game/domain/models/game_config.dart';
import 'package:dart_lodge/features/history/domain/turn_breakdown.dart';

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

void main() {
  setUp(() => _sequence = 0);

  test('builds the final Burma Road turn when there is no LegCompleted event', () {
    final competitor = Competitor(
      competitorId: 'c1',
      gameId: 'game-1',
      type: CompetitorType.solo,
      name: 'Player 1',
      players: const [
        CompetitorPlayer(playerId: 'p1', rotationPosition: 0),
      ],
    );
    final game = Game(
      gameId: 'game-1',
      gameType: GameType.burmaRoad,
      config: const GameConfig.burmaRoad(
        numbers: [20],
        includeDoubles: false,
        includeTriples: false,
        includeThreeInABed: false,
        includeBull: false,
      ),
      startTime: DateTime.utc(2024, 1, 1),
    );
    final events = [
      _event('GameCreated', {}),
      _event('TurnStarted', {'competitor_id': 'c1'}),
      _event('DartThrown', {
        'competitor_id': 'c1',
        'segment': 20,
        'multiplier': 3,
        'score': 60,
      }),
      _event('TurnEnded', {'competitor_id': 'c1', 'reason': 'normal'}),
      _event('GameCompleted', {'winner_competitor_id': 'c1'}),
    ];

    final result = const TurnBreakdownBuilder().build(
      game: game,
      competitors: [competitor],
      events: events,
    );

    final turn = result[1]!.turns.single;
    expect(turn.round, 1);
    expect(turn.targetLabel, '20');
    expect(turn.darts, ['T20']);
    expect(turn.turnScore, 60);
    expect(turn.runningTotal, 100);
    expect(turn.targetCompleted, isTrue);
  });
}
