import '../ball.dart';
import '../score_command.dart';

class WicketCommand extends ScoreCommand {
  final WicketType wicketType;
  final String batsmanId; // Only who got out
  final String? fielderId;
  final bool didCross;
  final int completedRuns;
  final String? nextBatsmanId;

  const WicketCommand({
    required this.wicketType,
    required this.batsmanId,
    this.fielderId,
    this.didCross = false,
    this.completedRuns = 0,
    this.nextBatsmanId,
    super.fieldX,
    super.fieldY,
    super.pitchZone,
  });

  @override
  List<Object?> get props => [
    wicketType,
    batsmanId,
    fielderId,
    didCross,
    completedRuns,
    nextBatsmanId,
    fieldX,
    fieldY,
  ];
}
