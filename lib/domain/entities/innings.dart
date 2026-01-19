import 'package:equatable/equatable.dart';
import 'ball.dart';

class Innings extends Equatable {
  final String id;
  final String battingTeamId;
  final String bowlingTeamId;
  final List<Ball> balls;
  final int target; // 0 if first innings

  // Current State Tracking
  final int currentOverNumber;
  final String? strikerId;
  final String? nonStrikerId;
  final String? bowlerId;

  const Innings({
    required this.id,
    required this.battingTeamId,
    required this.bowlingTeamId,
    this.balls = const [],
    this.target = 0,
    this.currentOverNumber = 0,
    this.strikerId,
    this.nonStrikerId,
    this.bowlerId,
  });

  int get totalRuns => balls.fold(0, (sum, ball) => sum + ball.totalRuns);
  int get totalWickets => balls.where((b) => b.isWicket).length;
  // This is a simplified legal ball count, obviously overs need more logic usually
  int get legalBallsDelivered => balls.where((b) => b.isLegalDelivery).length;
  String get oversDisplay {
    final overs = legalBallsDelivered ~/ 6;
    final remaining = legalBallsDelivered % 6;
    return '$overs.$remaining';
  }

  @override
  List<Object?> get props => [
    id,
    battingTeamId,
    bowlingTeamId,
    balls,
    target,
    currentOverNumber,
    strikerId,
    nonStrikerId,
    bowlerId,
  ];

  Innings copyWith({
    String? id,
    String? battingTeamId,
    String? bowlingTeamId,
    List<Ball>? balls,
    int? target,
    int? currentOverNumber,
    String? strikerId,
    String? nonStrikerId,
    String? bowlerId,
  }) {
    return Innings(
      id: id ?? this.id,
      battingTeamId: battingTeamId ?? this.battingTeamId,
      bowlingTeamId: bowlingTeamId ?? this.bowlingTeamId,
      balls: balls ?? this.balls,
      target: target ?? this.target,
      currentOverNumber: currentOverNumber ?? this.currentOverNumber,
      strikerId: strikerId ?? this.strikerId,
      nonStrikerId: nonStrikerId ?? this.nonStrikerId,
      bowlerId: bowlerId ?? this.bowlerId,
    );
  }
}
