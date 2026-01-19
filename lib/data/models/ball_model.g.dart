// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ball_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BallModel _$BallModelFromJson(Map<String, dynamic> json) => BallModel(
  id: json['id'] as String,
  strikerId: json['strikerId'] as String,
  nonStrikerId: json['nonStrikerId'] as String,
  bowlerId: json['bowlerId'] as String,
  runValue: (json['runValue'] as num?)?.toInt() ?? 0,
  extraType:
      $enumDecodeNullable(_$ExtraTypeEnumMap, json['extraType']) ??
      ExtraType.none,
  wicketType:
      $enumDecodeNullable(_$WicketTypeEnumMap, json['wicketType']) ??
      WicketType.none,
  fielderId: json['fielderId'] as String?,
  isFreeHit: json['isFreeHit'] as bool? ?? false,
  fieldX: (json['fieldX'] as num?)?.toDouble(),
  fieldY: (json['fieldY'] as num?)?.toDouble(),
  pitchZone:
      $enumDecodeNullable(_$PitchZoneEnumMap, json['pitchZone']) ??
      PitchZone.none,
  shotAngle: (json['shotAngle'] as num?)?.toDouble(),
  shotDist: (json['shotDist'] as num?)?.toDouble(),
  commentary: json['commentary'] as String?,
);

Map<String, dynamic> _$BallModelToJson(BallModel instance) => <String, dynamic>{
  'id': instance.id,
  'strikerId': instance.strikerId,
  'nonStrikerId': instance.nonStrikerId,
  'bowlerId': instance.bowlerId,
  'runValue': instance.runValue,
  'extraType': _$ExtraTypeEnumMap[instance.extraType]!,
  'wicketType': _$WicketTypeEnumMap[instance.wicketType]!,
  'fielderId': instance.fielderId,
  'isFreeHit': instance.isFreeHit,
  'fieldX': instance.fieldX,
  'fieldY': instance.fieldY,
  'pitchZone': _$PitchZoneEnumMap[instance.pitchZone]!,
  'shotAngle': instance.shotAngle,
  'shotDist': instance.shotDist,
  'commentary': instance.commentary,
};

const _$ExtraTypeEnumMap = {
  ExtraType.none: 'none',
  ExtraType.wide: 'wide',
  ExtraType.noBall: 'noBall',
  ExtraType.bye: 'bye',
  ExtraType.legBye: 'legBye',
  ExtraType.penalty: 'penalty',
};

const _$WicketTypeEnumMap = {
  WicketType.bowled: 'bowled',
  WicketType.caught: 'caught',
  WicketType.lbw: 'lbw',
  WicketType.runOut: 'runOut',
  WicketType.stumped: 'stumped',
  WicketType.hitWicket: 'hitWicket',
  WicketType.caughtAndBowled: 'caughtAndBowled',
  WicketType.hitBallTwice: 'hitBallTwice',
  WicketType.obstructingField: 'obstructingField',
  WicketType.timedOut: 'timedOut',
  WicketType.none: 'none',
};

const _$PitchZoneEnumMap = {
  PitchZone.short: 'short',
  PitchZone.goodLength: 'goodLength',
  PitchZone.full: 'full',
  PitchZone.yorker: 'yorker',
  PitchZone.none: 'none',
};
