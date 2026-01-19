import 'package:equatable/equatable.dart';

enum WicketType {
  bowled,
  caught,
  lbw,
  runOut,
  stumped,
  hitWicket,
  caughtAndBowled,
  hitBallTwice,
  obstructingField,
  timedOut,
  none,
}

enum ExtraType { none, wide, noBall, bye, legBye, penalty }

enum PitchZone { short, goodLength, full, yorker, none }

class Ball extends Equatable {
  final String id;
  final String strikerId;
  final String nonStrikerId;
  final String bowlerId;
  final int runValue;
  final ExtraType extraType;
  final WicketType wicketType;
  final String? fielderId; // For catch/runout
  final bool isFreeHit;

  // Visuals & AI
  final double? fieldX;
  final double? fieldY;
  final PitchZone pitchZone;
  final double? shotAngle;
  final double? shotDist;
  final String? commentary;

  const Ball({
    required this.id,
    required this.strikerId,
    required this.nonStrikerId,
    required this.bowlerId,
    this.runValue = 0,
    this.extraType = ExtraType.none,
    this.wicketType = WicketType.none,
    this.fielderId,
    this.isFreeHit = false,
    this.fieldX,
    this.fieldY,
    this.pitchZone = PitchZone.none,
    this.shotAngle,
    this.shotDist,
    this.commentary,
  });

  bool get isLegalDelivery =>
      extraType != ExtraType.wide && extraType != ExtraType.noBall;
  bool get isWicket => wicketType != WicketType.none;
  int get totalRuns =>
      runValue +
      (extraType == ExtraType.wide || extraType == ExtraType.noBall ? 1 : 0);

  @override
  List<Object?> get props => [
    id,
    strikerId,
    nonStrikerId,
    bowlerId,
    runValue,
    extraType,
    wicketType,
    fielderId,
    isFreeHit,
    fieldX,
    fieldY,
    pitchZone,
    shotAngle,
    shotDist,
    commentary,
  ];
}
