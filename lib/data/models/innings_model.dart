import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/innings.dart';
import 'ball_model.dart';

part 'innings_model.g.dart';

@JsonSerializable(explicitToJson: true)
class InningsModel extends Innings {
  @override
  @JsonKey(name: 'balls')
  final List<BallModel> balls;

  const InningsModel({
    required super.id,
    required super.battingTeamId,
    required super.bowlingTeamId,
    this.balls = const [],
    super.target = 0,
    super.currentOverNumber = 0,
    super.strikerId,
    super.nonStrikerId,
    super.bowlerId,
  }) : super(balls: balls);

  factory InningsModel.fromJson(Map<String, dynamic> json) =>
      _$InningsModelFromJson(json);
  Map<String, dynamic> toJson() => _$InningsModelToJson(this);

  factory InningsModel.fromEntity(Innings innings) {
    return InningsModel(
      id: innings.id,
      battingTeamId: innings.battingTeamId,
      bowlingTeamId: innings.bowlingTeamId,
      balls: innings.balls.map((b) => BallModel.fromEntity(b)).toList(),
      target: innings.target,
      currentOverNumber: innings.currentOverNumber,
      strikerId: innings.strikerId,
      nonStrikerId: innings.nonStrikerId,
      bowlerId: innings.bowlerId,
    );
  }
}
