import 'package:flutter_test/flutter_test.dart';
import 'package:cricket_scorer/domain/logic/strike_rotation_manager.dart';

void main() {
  late StrikeRotationManager manager;

  setUp(() {
    manager = StrikeRotationManager();
  });

  group('StrikeRotationManager', () {
    const s = "Striker";
    const ns = "NonStriker";

    test('Rotation on Odd Runs (1 run)', () {
      final state = manager.calculateNextStrikeState(
        currentStrikerId: s,
        currentNonStrikerId: ns,
        runs: 1,
        isOverComplete: false,
        isWicket: false,
      );
      expect(state.strikerId, ns);
      expect(state.nonStrikerId, s);
    });

    test('No Rotation on Even Runs (2 runs)', () {
      final state = manager.calculateNextStrikeState(
        currentStrikerId: s,
        currentNonStrikerId: ns,
        runs: 2,
        isOverComplete: false,
        isWicket: false,
      );
      expect(state.strikerId, s);
      expect(state.nonStrikerId, ns);
    });

    test('Rotation on Over Complete (0 runs)', () {
      final state = manager.calculateNextStrikeState(
        currentStrikerId: s,
        currentNonStrikerId: ns,
        runs: 0,
        isOverComplete: true,
        isWicket: false,
      );
      // Helper: After over, Striker end becomes NonStriker end.
      // Positions stick, roles swap.
      // 0 runs: s at Striker end. ns at NonStriker end.
      // Over ends. New bowler bowls from NonStriker end (now Striker end).
      // So ns (who is at that end) becomes Striker.
      expect(state.strikerId, ns);
      expect(state.nonStrikerId, s);
    });

    test('Rotation on Odd Runs + Over Complete (1 run last ball)', () {
      // 1 run: S runs to NS end. NS runs to S end.
      // Current: S at NS end. NS at S end.
      // Over ends. Bowler bowls from NS end (where S is).
      // So S should face.
      final state = manager.calculateNextStrikeState(
        currentStrikerId: s,
        currentNonStrikerId: ns,
        runs: 1,
        isOverComplete: true,
        isWicket: false,
      );
      expect(state.strikerId, s);
      expect(state.nonStrikerId, ns);
    });

    test('Wicket falls (Caught)', () {
      final state = manager.calculateNextStrikeState(
        currentStrikerId: s,
        currentNonStrikerId: ns,
        runs: 0,
        isOverComplete: false,
        isWicket: true,
        newBatsmanId: "NewBat",
      );
      expect(state.strikerId, "NewBat");
      expect(state.nonStrikerId, ns);
    });

    test('Wicket falls + Over Ends (Caught on last ball)', () {
      // Caught: NewBat replaces Striker. Runs=0.
      // Positions: NewBat at Striker End. NS at NS End.
      // Over Ends: Roles swap.
      // Expect: NewBat -> NS. NS -> Striker.
      final state = manager.calculateNextStrikeState(
        currentStrikerId: s,
        currentNonStrikerId: ns,
        runs: 0,
        isOverComplete: true,
        isWicket: true,
        newBatsmanId: "NewBat",
      );
      expect(state.strikerId, ns);
      expect(state.nonStrikerId, "NewBat");
    });
  });
}
