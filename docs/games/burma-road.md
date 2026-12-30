# Burma Road

Burma Road is a multi-player, rounds-based scoring game. Each competitor
completes the same configured target sequence; the highest final score wins.
If the highest score is tied, the game ends as a draw with no sole winner.

## Configuration

- Starting score: 40 points.
- Number targets: a configurable subset of 1–20, defaulting to 20 down to 13.
- Direction: number targets are visited high-to-low or low-to-high.
- The default target sequence is 20, 19, Doubles, 18, 17, Triples, 16, 15,
  Bull, 14, 13, and 3 in a Bed.
- Doubles, Triples, and Bull are inserted after every two number targets;
  3 in a Bed is last. All special targets are enabled by default and can be
  disabled in game configuration.

## Scoring and turns

- A turn consists of up to three darts.
- For a numbered target, only darts in that number score; each scores its
  normal board value.
- For Doubles or Triples, each dart in any double or triple scores its normal
  board value.
- For Bull, either single or double bull scores its normal board value.
- During 3 in a Bed, darts score only when all three darts in the turn land on
  the same number from 1–20, or when all three land in the bull area. Single
  and double bulls may be mixed. A partial attempt scores no darts and counts
  as a missed target.
- Manual entry is target-specific: a number offers its single, double, triple,
  and MISS; Doubles offers D1–D20, DB, and MISS; Triples offers T1–T20 and
  MISS; Bull offers SB, DB, and MISS. 3 in a Bed offers the full board,
  including both bulls. Camera-first entry and corrections use the same
  target-specific options.
- If the turn does not hit its target, halve the competitor's accumulated score,
  rounding down to a whole point.
- At the end of a turn, that competitor advances to the next target. A player
  may advance before throwing or after one or two darts; each unthrown dart is
  recorded as a MISS and does not count as a hit.
- The game completes after every competitor has played the final target.

## Event replay

Throws and turn boundaries use the shared `DartThrown`, `TurnStarted`,
`TurnEnded`, and `GameCompleted` events. The engine derives score, target
progress, completion, and winner from those events; computed statistics are not
stored.
