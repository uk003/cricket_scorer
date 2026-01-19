import '../score_command.dart';

class RunCommand extends ScoreCommand {
  final int runs;
  final String batsmanId;

  const RunCommand({
    required this.runs,
    required this.batsmanId,
    super.fieldX,
    super.fieldY,
    super.pitchZone,
  });

  @override
  List<Object?> get props => [runs, batsmanId, fieldX, fieldY];
}
