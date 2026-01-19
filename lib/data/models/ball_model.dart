import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/ball.dart';

part 'ball_model.g.dart';

@JsonSerializable()
class BallModel extends Ball {
  const BallModel({
    required super.id,
    required super.strikerId,
    required super.nonStrikerId,
    required super.bowlerId,
    super.runValue,
    super.extraType,
    super.wicketType,
    super.fielderId,
    super.isFreeHit,
    super.fieldX,
    super.fieldY,
    super.pitchZone,
    super.shotAngle,
    super.shotDist,
    super.commentary,
  });

  factory BallModel.fromJson(Map<String, dynamic> json) =>
      _$BallModelFromJson(json);

  Map<String, dynamic> toJson() => _$BallModelToJson(this);

  factory BallModel.fromEntity(Ball ball) {
    return BallModel(
      id: ball.id,
      strikerId: ball.strikerId,
      nonStrikerId: ball.nonStrikerId,
      bowlerId: ball.bowlerId,
      runValue: ball.runValue,
      extraType: ball.extraType,
      wicketType: ball.wicketType,
      fielderId: ball.fielderId,
      isFreeHit: ball.isFreeHit,
      fieldX: ball.fieldX,
      fieldY: ball.fieldY,
      pitchZone: ball.pitchZone,
      shotAngle: ball.shotAngle,
      shotDist: ball.shotDist,
      commentary: ball.commentary,
    );
  }
}
