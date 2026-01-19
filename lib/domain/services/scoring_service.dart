import '../entities/match.dart';
import '../entities/score_command.dart';

abstract class ScoringService {
  /// Validates and applies a score command to the current match state.
  /// Returns the updated match state.
  Future<CricketMatch> applyCommand(CricketMatch match, ScoreCommand command);

  /// Reverts the last action from the match state.
  /// Returns the updated match state.
  Future<CricketMatch> undoLastCommand(CricketMatch match);
}
