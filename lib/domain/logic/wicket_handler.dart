import '../entities/ball.dart';

class WicketHandler {
  /// Defines if a wicket type is credited to the bowler.
  bool isBowlerWicket(WicketType type) {
    switch (type) {
      case WicketType.bowled:
      case WicketType.caught:
      case WicketType.lbw:
      case WicketType.stumped:
      case WicketType.hitWicket:
      case WicketType.caughtAndBowled:
        return true;
      case WicketType.runOut:
      case WicketType.hitBallTwice:
      case WicketType.obstructingField:
      case WicketType.timedOut:
      case WicketType.none:
        return false;
    }
  }

  /// Returns true if the batsman who faced the ball is out.
  /// Ideally, for RunOut, it could be the non-striker.
  /// But this method just checks if the TYPE implies the striker *could* be out naturally.
  /// Handling "Who is out" requires input from UI (selection).
  /// This class handles the rules.

  bool requiresFielder(WicketType type) {
    return type == WicketType.caught ||
        type == WicketType.runOut ||
        type == WicketType.stumped ||
        type == WicketType.caughtAndBowled;
    // CaughtAndBowled fielder is the bowler himself, but technically a fielder involved.
  }
}
