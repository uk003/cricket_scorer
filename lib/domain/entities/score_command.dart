import 'package:equatable/equatable.dart';
import 'ball.dart';

abstract class ScoreCommand extends Equatable {
  final double? fieldX;
  final double? fieldY;
  final PitchZone pitchZone;

  const ScoreCommand({
    this.fieldX,
    this.fieldY,
    this.pitchZone = PitchZone.none,
  });

  /// Execute the command to apply changes to the match state
  // In a real implementation, this would return a new state or modify a store
  // For now, we define the structure.
  // Future<MatchState> execute(MatchState currentState);

  /// Undo the command to revert changes
  // Future<MatchState> undo(MatchState currentState);

  @override
  List<Object?> get props => [fieldX, fieldY, pitchZone];
}
