class StrikeState {
  final String strikerId;
  final String nonStrikerId;

  const StrikeState(this.strikerId, this.nonStrikerId);
}

class StrikeRotationManager {
  /// Calculates the next striker and non-striker positions based on the event.
  ///
  /// [currentStrikerId] - ID of batsman currently facing.
  /// [currentNonStrikerId] - ID of batsman at non-striker end.
  /// [runs] - Runs scored (excluding extras that don't change strike, checking internal extra type logic usually).
  /// [isOverComplete] - True if this ball finished the over.
  /// [isWicket] - True if a wicket fell.
  /// [newBatsmanId] - Required if [isWicket] is true.
  ///
  /// Returns [StrikeState] with updated IDs.
  StrikeState calculateNextStrikeState({
    required String currentStrikerId,
    required String currentNonStrikerId,
    required int runs,
    required bool isOverComplete,
    required bool isWicket,
    String? newBatsmanId,
    bool didCross = false,
    String? batsmanOutId, // ID of the batsman who was dismissed
  }) {
    String nextStriker = currentStrikerId;
    String nextNonStriker = currentNonStrikerId;

    // 1. Handle Runs (Odd runs = swap)
    // For wickets (Run Out), runs might be scored *before* the wicket.
    // If it's a basic Catch/Bowled, runs=0 usually.
    // If Run Out, 'runs' parameter should reflect completed runs.
    bool swappedOnRuns = runs % 2 != 0;
    if (swappedOnRuns) {
      final temp = nextStriker;
      nextStriker = nextNonStriker;
      nextNonStriker = temp;
    }

    // 2. Handle Crossing on Wicket (Specific to Run Out generally)
    // Valid for: Run Out, Obstructing, etc.
    // For Catch/Bowled: Modern rule says new batter takes strike, crossing ignored.
    // We assume 'didCross' is passed ONLY if relevant (UI/Service logic determines relevance).
    if (isWicket && didCross) {
      // If they crossed, swap positions BEFORE replacing the dismissed batter.
      // But wait, 'swappedOnRuns' already accounted for completed runs?
      // No, 'runs' is completed runs. 'didCross' implies crossing *during* the incomplete run (if any) or just a manual override.
      // Let's assume 'runs' handles the completed runs logic.
      // 'didCross' implies an EXTRA swap for the wicket ball itself?

      // Actually simplest logic:
      // IF Wicket:
      //   IF (strikerOut):
      //      nextStriker = newBatsman;
      //   ELSE (nonStrikerOut):
      //      nextNonStriker = newBatsman;

      // THEN:
      //   IF (didCross): Swap Ends (The new batter stays where they were put, then we swap? No).

      // Let's re-think standard:
      // 1. Apply completed runs crossing. (Done above `swappedOnRuns`)
      // 2. Determine who is OUT based on current positions.
      // 3. If they Crossed explicitly (e.g. while ball in air for Catch - OLD RULE, or Run Out mid-pitch):
      //    Swap ends.
      // 4. Replace the dismissed player with New Batter.

      final temp = nextStriker;
      nextStriker = nextNonStriker;
      nextNonStriker = temp;
    }

    // 3. Handle Wicket Replacement
    if (isWicket) {
      if (newBatsmanId == null) {
        throw ArgumentError("newBatsmanId cannot be null if isWicket is true");
      }

      // Who is out?
      // We need to match batsmanOutId to nextStriker or nextNonStriker.
      // Note: `batsmanOutId` refers to the ID *before* run swaps?
      // No, usually it refers to the person. We find who that person is now.

      if (batsmanOutId == nextStriker) {
        nextStriker = newBatsmanId;
      } else if (batsmanOutId == nextNonStriker) {
        nextNonStriker = newBatsmanId;
      } else {
        // Fallback: If not specified, assume Striker out (e.g. Bowled/Caught)
        if (batsmanOutId == null) {
          nextStriker = newBatsmanId;
        } else {
          // Maybe they swapped due to runs and we are confused?
          // Just find them.
          if (batsmanOutId == currentStrikerId) {
            // If original striker is out, where are they now?
            // If swappedOnRuns is true, they are at NonStriker end.
            if (swappedOnRuns) {
              nextNonStriker = newBatsmanId;
            } else {
              nextStriker = newBatsmanId;
            }
          } else {
            // Original non-striker out
            if (swappedOnRuns) {
              nextStriker = newBatsmanId;
            } else {
              nextNonStriker = newBatsmanId;
            }
          }
        }
      }
    }

    // 4. Handle Over Complete
    if (isOverComplete) {
      // Swap roles (Whoever is at non-striker end becomes striker)
      final temp = nextStriker;
      nextStriker = nextNonStriker;
      nextNonStriker = temp;
    }

    return StrikeState(nextStriker, nextNonStriker);
  }
}
