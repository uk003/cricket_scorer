// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchModel _$MatchModelFromJson(Map<String, dynamic> json) => MatchModel(
  id: json['id'] as String,
  teamAId: json['teamAId'] as String,
  teamBId: json['teamBId'] as String,
  teamAName: json['teamAName'] as String,
  teamBName: json['teamBName'] as String,
  teamAPlayers:
      (json['teamAPlayers'] as List<dynamic>?)
          ?.map((e) => PlayerModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  teamBPlayers:
      (json['teamBPlayers'] as List<dynamic>?)
          ?.map((e) => PlayerModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  status:
      $enumDecodeNullable(_$MatchStatusEnumMap, json['status']) ??
      MatchStatus.future,
  tossWinnerId: json['tossWinnerId'] as String?,
  tossDecision: $enumDecodeNullable(
    _$TossDecisionEnumMap,
    json['tossDecision'],
  ),
  totalOvers: (json['totalOvers'] as num).toInt(),
  maxOversPerBowler: (json['maxOversPerBowler'] as num?)?.toInt() ?? 0,
  innings:
      (json['innings'] as List<dynamic>?)
          ?.map((e) => InningsModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$MatchModelToJson(MatchModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'teamAId': instance.teamAId,
      'teamBId': instance.teamBId,
      'teamAName': instance.teamAName,
      'teamBName': instance.teamBName,
      'status': _$MatchStatusEnumMap[instance.status]!,
      'tossWinnerId': instance.tossWinnerId,
      'tossDecision': _$TossDecisionEnumMap[instance.tossDecision],
      'totalOvers': instance.totalOvers,
      'maxOversPerBowler': instance.maxOversPerBowler,
      'teamAPlayers': instance.teamAPlayers.map((e) => e.toJson()).toList(),
      'teamBPlayers': instance.teamBPlayers.map((e) => e.toJson()).toList(),
      'innings': instance.innings.map((e) => e.toJson()).toList(),
    };

const _$MatchStatusEnumMap = {
  MatchStatus.past: 'past',
  MatchStatus.live: 'live',
  MatchStatus.future: 'future',
};

const _$TossDecisionEnumMap = {
  TossDecision.bat: 'bat',
  TossDecision.bowl: 'bowl',
};
