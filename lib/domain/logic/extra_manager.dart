import '../entities/ball.dart';

class ExtraManager {
  /// Returns the run value associated with the extra type (usually 1).
  /// Penalties might be 5, but for standard wides/no-balls it's 1.
  int getExtraRuns(ExtraType type) {
    switch (type) {
      case ExtraType.wide:
      case ExtraType.noBall:
        return 1;
      case ExtraType.penalty:
        return 5;
      case ExtraType.bye:
      case ExtraType.legBye:
      case ExtraType.none:
        return 0; // These runs are counted in the ball's runValue, not as "extra" addition to the ball runs usually?
      // Wait. If it's a Bye 4.
      // The Ball runValue = 4? Or is it 0 and we add 4 extras?
      // Convention: runValue usually stores the physical runs run or boundary hit.
      // For Bye/LegBye, these are extras.
      // So they should be stored in 'extras' count, not batsman's runs.
      // So runValue should be 4. But we need to know it's BYE.
      // So totalRuns = 4 (Bye).
    }
  }

  /// Determines if the ball counts as a legal delivery (increment over).
  bool isLegalDelivery(ExtraType type) {
    return type != ExtraType.wide && type != ExtraType.noBall;
  }
}
