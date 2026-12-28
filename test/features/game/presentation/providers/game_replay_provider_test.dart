import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:riverpod/riverpod.dart';

import 'package:dart_lodge/core/persistence/database_provider.dart';
import 'package:dart_lodge/core/utils/constants.dart';
import 'package:dart_lodge/features/game/domain/entities/competitor.dart';
import 'package:dart_lodge/features/game/domain/entities/game.dart';
import 'package:dart_lodge/features/game/domain/models/game_config.dart';
import 'package:dart_lodge/features/game/presentation/providers/game_replay_provider.dart';

import 'active_game_notifier_test.mocks.dart';

void main() {
  test('loaded game state replays Burma Road games', () async {
    final gameRepository = MockGameRepository();
    final eventRepository = MockGameEventRepository();
    final game = Game(
      gameId: 'g1',
      gameType: GameType.burmaRoad,
      config: const GameConfig.burmaRoad(),
      startTime: DateTime(2025),
    );
    final competitors = [
      Competitor(
        competitorId: 'c1',
        gameId: 'g1',
        type: CompetitorType.solo,
        name: 'Player 1',
        players: [CompetitorPlayer(playerId: 'p1', rotationPosition: 0)],
      ),
    ];

    when(gameRepository.getGame('g1')).thenAnswer((_) async => game);
    when(gameRepository.getCompetitors('g1'))
        .thenAnswer((_) async => competitors);
    when(eventRepository.getEventsForGame('g1')).thenAnswer((_) async => []);

    final container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(gameRepository),
        gameEventRepositoryProvider.overrideWithValue(eventRepository),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(loadedGameStateProvider('g1').future);

    expect(state?.gameType, GameType.burmaRoad);
  });
}
