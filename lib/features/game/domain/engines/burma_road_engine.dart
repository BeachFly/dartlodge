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

  static String targetForRound(List<String> targets, int round) {
    if (targets.isEmpty) return '20';
    final idx = (round - 1).clamp(0, targets.length - 1).toInt();
    return targets[idx];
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
      return 0;
    }

    final targetNum = int.tryParse(target);
    if (targetNum != null && segment == targetNum) {
      return segment * multiplier;
    }
    return 0;
  }

  static bool turnHitsTarget({
    required List<String> darts,
    required String target,
  }) {
    if (target == '3 IN A BED') {
      if (darts.length != 3) return false;
      final number = _numberForDart(darts.first);
      return number != null &&
          darts.every((dart) => _numberForDart(dart) == number);
    }
    return darts.any((dart) => _labelMatchesTarget(dart, target));
  }

  static int? _numberForDart(String label) {
    if (label == 'MISS') return null;
    if (label == 'SB' || label == 'DB') return 25;
    final number = label.startsWith('D') || label.startsWith('T')
        ? int.tryParse(label.substring(1))
        : int.tryParse(label);
    return number != null && number >= 1 && number <= 20 ? number : null;
  }

  static int _scoreForDartLabel(String label) {
    if (label == 'MISS') return 0;
    if (label == 'SB') return 25;
    if (label == 'DB') return 50;
    if (label.startsWith('D')) {
      return (int.tryParse(label.substring(1)) ?? 0) * 2;
    }
    if (label.startsWith('T')) {
      return (int.tryParse(label.substring(1)) ?? 0) * 3;
    }
    return int.tryParse(label) ?? 0;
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
    final target = targetForRound(state.burmaRoadTargets, comp.practiceRound);
    final earned = _pointsForDart(target, segment, multiplier, rawScore);

    final dartLabel = _formatDartLabel(segment, multiplier);
    final updatedComp = comp.copyWith(
      score: comp.score + earned,
      dartThrows: [...comp.dartThrows, dartLabel],
      practiceSuccesses: earned > 0
          ? comp.practiceSuccesses + 1
          : comp.practiceSuccesses,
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
    final totalRounds = state.burmaRoadTargets.isEmpty
        ? 1
        : state.burmaRoadTargets.length;

    final turnCount = state.dartsThrownInTurn.clamp(0, comp.dartThrows.length);
    final turnDarts = turnCount == 0
        ? const <String>[]
        : comp.dartThrows.sublist(comp.dartThrows.length - turnCount);
    final target = targetForRound(state.burmaRoadTargets, comp.practiceRound);
    final hitAnything = turnHitsTarget(darts: turnDarts, target: target);
    final bedScore = target == '3 IN A BED' && hitAnything
        ? turnDarts.fold<int>(
            0,
            (score, dart) => score + _scoreForDartLabel(dart),
          )
        : 0;

    final score = !hitAnything ? (comp.score ~/ 2) : comp.score + bedScore;
    final nextRound = comp.practiceRound + 1;
    final finishedAllRounds = nextRound > totalRounds;

    final updatedComp = comp.copyWith(
      score: score,
      practiceSuccesses: target == '3 IN A BED' && hitAnything
          ? comp.practiceSuccesses + turnDarts.length
          : comp.practiceSuccesses,
      practiceRound: finishedAllRounds ? comp.practiceRound : nextRound,
      isComplete: finishedAllRounds,
    );

    final updatedCompetitors = [
      for (int i = 0; i < state.competitors.length; i++)
        if (i == idx) updatedComp else state.competitors[i],
    ];

    final allDone = updatedCompetitors.every((c) => c.isComplete);
    if (allDone) {
      final highestScore = updatedCompetitors
          .map((competitor) => competitor.score)
          .reduce((a, b) => a > b ? a : b);
      final leaders = updatedCompetitors
          .where((competitor) => competitor.score == highestScore)
          .toList();
      final winner = leaders.length == 1 ? leaders.single : null;
      return EngineResult(
        state: state.copyWith(
          competitors: updatedCompetitors,
          dartsThrownInTurn: 0,
          turnActive: false,
          isComplete: true,
          winnerCompetitorId: winner?.competitorId,
          status: GameEngineStatus.completed,
        ),
        outcome: LegOutcome.gameCompleted,
        winnerCompetitorId: winner?.competitorId,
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
    final targetNum = int.tryParse(target);
    if (targetNum == null) return false;
    return label == '$targetNum' ||
        label == 'D$targetNum' ||
        label == 'T$targetNum';
  }
}
