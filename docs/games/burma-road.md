# Burma Road

Burma Road is a multi-player, rounds-based scoring game. Each competitor
completes the same configured target sequence; the highest final score wins.
If the highest score is tied, the game ends as a draw with no sole winner.

## Configuration

- Starting score: 40 points.
- Number targets: a configurable subset of 1–20, defaulting to 20 down to 12.
- Direction: number targets are visited high-to-low or low-to-high.
- Special targets follow the number targets in this order: Doubles, Triples,
  3 in a Bed, Bull. Doubles, Triples, and Bull are enabled by default; 3 in a
  Bed is optional and disabled by default.

## Scoring and turns

- A turn consists of up to three darts.
- For a numbered target, only darts in that number score; each scores its
  normal board value.
- For Doubles or Triples, each dart in any double or triple scores its normal
  board value.
- For Bull, either single or double bull scores its normal board value.
- During 3 in a Bed, darts score their normal board value as thrown. The target
  is hit only when all three darts in the turn land on the same number from
  1–20. A partial attempt does not count as hitting the target.
- If the turn does not hit its target, halve the competitor's accumulated score,
  rounding down to a whole point.
- At the end of a turn, that competitor advances to the next target. A player
  may advance after one or two darts; unthrown darts do not count as hits.
- The game completes after every competitor has played the final target.

## Event replay

Throws and turn boundaries use the shared `DartThrown`, `TurnStarted`,
`TurnEnded`, and `GameCompleted` events. The engine derives score, target
progress, completion, and winner from those events; computed statistics are not
stored.
