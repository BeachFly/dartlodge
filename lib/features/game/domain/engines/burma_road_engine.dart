import '../entities/game_event.dart';
import '../models/game_state.dart';
import 'base_game_engine.dart';

class BurmaRoadEngine implements GameEngine {
  const BurmaRoadEngine();

  @override
  bool isValid(GameState state, GameEvent event) {
    if (state.isComplete && event.eventType != 'GameCompleted') {
      return false;
    }

    return switch (event.eventType) {
      'DartThrown' =>
        !state.isComplete &&
            state.turnActive &&
            state.dartsThrownInTurn < 3 &&
            state.competitors.isNotEmpty &&
            state.currentTurnIndex >= 0 &&
            state.currentTurnIndex < state.competitors.length,
      'TurnEnded' =>
        !state.isComplete &&
            state.competitors.isNotEmpty &&
            state.currentTurnIndex >= 0 &&
            state.currentTurnIndex < state.competitors.length,
      'TurnStarted' =>
        !state.isComplete &&
            state.competitors.isNotEmpty &&
            state.currentTurnIndex >= 0 &&
            state.currentTurnIndex < state.competitors.length,
      'GameCompleted' => true,
      _ => false,
    };
  }

  @override
  EngineResult apply(GameState state, GameEvent event) {
    return switch (event.eventType) {
      'DartThrown' => _applyDartThrown(state, event),
      'TurnEnded' => _applyTurnEnded(state, event),
      'TurnStarted' => _applyTurnStarted(state, event),
      'GameCompleted' => EngineResult(
          state: state.copyWith(
            isComplete: true,
            turnActive: false,
            status: GameEngineStatus.completed,
            winnerCompetitorId:
                (event.payload['winner_competitor_id'] ??
                        event.payload['winner_id'])
                    as String?,
          ),
          outcome: LegOutcome.gameCompleted,
          winnerCompetitorId:
              (event.payload['winner_competitor_id'] ??
                      event.payload['winner_id'])
                  as String?,
        ),
      _ => EngineResult(state: state, outcome: LegOutcome.none),
    };
  }

  String _targetForRound(GameState state, int round) {
    if (state.burmaRoadTargets.isEmpty) return '20';
    final idx = (round - 1).clamp(0, state.burmaRoadTargets.length - 1);
    return state.burmaRoadTargets[idx];
  }

  int _pointsForDart(String target, int segment, int multiplier, int rawScore) {
    if (segment == 0 || multiplier == 0) return 0;

    if (target == 'BULL') {
      return (segment == 25) ? rawScore : 0;
    }
    if (target == 'DOUBLE') {
      return multiplier == 2 ? rawScore : 0;
    }
    if (target == 'TRIPLE') {
      return multiplier == 3 ? rawScore : 0;
    }
    if (target == '3 IN A BED') {
      return (segment >= 1 && segment <= 20) ? rawScore : 0;
    }

    final targetNum = int.tryParse(target);
    if (targetNum != null && segment == targetNum) {
      return segment * multiplier;
    }
    return 0;
  }

  EngineResult _applyDartThrown(GameState state, GameEvent event) {
    if (state.isComplete) {
      return EngineResult(state: state, outcome: LegOutcome.none);
    }

    final payload = event.payload;
    final segment = (payload['segment'] as num?)?.toInt() ?? 0;
    final multiplier = (payload['multiplier'] as num?)?.toInt() ?? 0;
    final rawScore =
        (payload['score'] as num?)?.toInt() ?? (segment * multiplier);

    final idx = state.currentTurnIndex;
    final comp = state.competitors[idx];
    final target = _targetForRound(state, comp.practiceRound);
    final earned = _pointsForDart(target, segment, multiplier, rawScore);

    final dartLabel = _formatDartLabel(segment, multiplier);
    final updatedComp = comp.copyWith(
      score: comp.score + earned,
      dartThrows: [...comp.dartThrows, dartLabel],
      practiceSuccesses:
          earned > 0 ? comp.practiceSuccesses + 1 : comp.practiceSuccesses,
    );

    final updatedCompetitors = [
      for (int i = 0; i < state.competitors.length; i++)
        if (i == idx) updatedComp else state.competitors[i],
    ];

    final nextDartsInTurn = state.dartsThrownInTurn + 1;

    return EngineResult(
      state: state.copyWith(
        competitors: updatedCompetitors,
        dartsThrownInTurn: nextDartsInTurn,
        turnActive: nextDartsInTurn < 3,
        status: GameEngineStatus.inProgress,
      ),
      outcome: LegOutcome.none,
    );
  }

  EngineResult _applyTurnEnded(GameState state, GameEvent event) {
    final idx = state.currentTurnIndex;
    final comp = state.competitors[idx];
    final totalRounds =
        state.burmaRoadTargets.isEmpty ? 1 : state.burmaRoadTargets.length;

    final turnCount = state.dartsThrownInTurn.clamp(0, comp.dartThrows.length);
    final turnDarts = turnCount == 0
        ? const <String>[]
        : comp.dartThrows.sublist(comp.dartThrows.length - turnCount);
    final target = _targetForRound(state, comp.practiceRound);
    final hitAnything =
        turnDarts.any((label) => _labelMatchesTarget(label, target));

    final halvedScore = !hitAnything ? (comp.score ~/ 2) : comp.score;
    final nextRound = comp.practiceRound + 1;
    final finishedAllRounds = nextRound > totalRounds;

    final updatedComp = comp.copyWith(
      score: halvedScore,
      practiceRound: finishedAllRounds ? comp.practiceRound : nextRound,
      isComplete: finishedAllRounds,
    );

    final updatedCompetitors = [
      for (int i = 0; i < state.competitors.length; i++)
        if (i == idx) updatedComp else state.competitors[i],
    ];

    final allDone = updatedCompetitors.every((c) => c.isComplete);
    if (allDone) {
      var winner = updatedCompetitors.first;
      for (final c in updatedCompetitors.skip(1)) {
        if (c.score > winner.score) winner = c;
      }
      return EngineResult(
        state: state.copyWith(
          competitors: updatedCompetitors,
          dartsThrownInTurn: 0,
          turnActive: false,
          isComplete: true,
          winnerCompetitorId: winner.competitorId,
          status: GameEngineStatus.completed,
        ),
        outcome: LegOutcome.gameCompleted,
        winnerCompetitorId: winner.competitorId,
      );
    }

    final nextTurnIndex = (idx + 1) % state.competitors.length;
    return EngineResult(
      state: state.copyWith(
        competitors: updatedCompetitors,
        currentTurnIndex: nextTurnIndex,
        dartsThrownInTurn: 0,
        turnActive: false,
      ),
      outcome: LegOutcome.none,
    );
  }

  EngineResult _applyTurnStarted(GameState state, GameEvent event) {
    return EngineResult(
      state: state.copyWith(
        dartsThrownInTurn: 0,
        turnActive: true,
        status: GameEngineStatus.inProgress,
      ),
      outcome: LegOutcome.none,
    );
  }

  static String _formatDartLabel(int segment, int multiplier) {
    if (multiplier == 0 || segment == 0) return 'MISS';
    if (segment == 25) return multiplier == 2 ? 'DB' : 'SB';
    if (multiplier == 2) return 'D$segment';
    if (multiplier == 3) return 'T$segment';
    return '$segment';
  }

  static bool _labelMatchesTarget(String label, String target) {
    if (label == 'MISS') return false;
    if (target == 'BULL') return label == 'SB' || label == 'DB';
    if (target == 'DOUBLE') return label.startsWith('D') || label == 'DB';
    if (target == 'TRIPLE') return label.startsWith('T');
    if (target == '3 IN A BED') return label != 'MISS';

    final targetNum = int.tryParse(target);
    if (targetNum == null) return false;
    return label == '$targetNum' ||
        label == 'D$targetNum' ||
        label == 'T$targetNum';
  }
}