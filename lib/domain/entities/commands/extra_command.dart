import '../ball.dart';
import '../score_command.dart';

class ExtraCommand extends ScoreCommand {
  final ExtraType extraType;
  final int runs; // e.g., 1 for wide, 4 for byes

  const ExtraCommand({
    required this.extraType,
    required this.runs,
    super.fieldX,
    super.fieldY,
    super.pitchZone,
  });

  @override
  List<Object?> get props => [extraType, runs, fieldX, fieldY];
}
