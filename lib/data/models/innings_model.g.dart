// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'innings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InningsModel _$InningsModelFromJson(Map<String, dynamic> json) => InningsModel(
  id: json['id'] as String,
  battingTeamId: json['battingTeamId'] as String,
  bowlingTeamId: json['bowlingTeamId'] as String,
  balls:
      (json['balls'] as List<dynamic>?)
          ?.map((e) => BallModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  target: (json['target'] as num?)?.toInt() ?? 0,
  currentOverNumber: (json['currentOverNumber'] as num?)?.toInt() ?? 0,
  strikerId: json['strikerId'] as String?,
  nonStrikerId: json['nonStrikerId'] as String?,
  bowlerId: json['bowlerId'] as String?,
);

Map<String, dynamic> _$InningsModelToJson(InningsModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'battingTeamId': instance.battingTeamId,
      'bowlingTeamId': instance.bowlingTeamId,
      'target': instance.target,
      'currentOverNumber': instance.currentOverNumber,
      'strikerId': instance.strikerId,
      'nonStrikerId': instance.nonStrikerId,
      'bowlerId': instance.bowlerId,
      'balls': instance.balls.map((e) => e.toJson()).toList(),
    };
