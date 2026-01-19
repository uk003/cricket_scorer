import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/match.dart';
import 'innings_model.dart';
import 'player_model.dart';

part 'match_model.g.dart';

@JsonSerializable(explicitToJson: true)
class MatchModel extends CricketMatch {
  @override
  @JsonKey(name: 'teamAPlayers')
  final List<PlayerModel> teamAPlayers;
  @override
  @JsonKey(name: 'teamBPlayers')
  final List<PlayerModel> teamBPlayers;
  @override
  @JsonKey(name: 'innings')
  final List<InningsModel> innings;

  const MatchModel({
    required super.id,
    required super.teamAId,
    required super.teamBId,
    required super.teamAName,
    required super.teamBName,
    this.teamAPlayers = const [],
    this.teamBPlayers = const [],
    super.status = MatchStatus.future,
    super.tossWinnerId,
    super.tossDecision,
    required super.totalOvers,
    super.maxOversPerBowler = 0,
    this.innings = const [],
  }) : super(
         innings: innings,
         teamAPlayers: teamAPlayers,
         teamBPlayers: teamBPlayers,
       );

  factory MatchModel.fromJson(Map<String, dynamic> json) =>
      _$MatchModelFromJson(json);
  Map<String, dynamic> toJson() => _$MatchModelToJson(this);

  factory MatchModel.fromEntity(CricketMatch match) {
    return MatchModel(
      id: match.id,
      teamAId: match.teamAId,
      teamBId: match.teamBId,
      teamAName: match.teamAName,
      teamBName: match.teamBName,
      teamAPlayers: match.teamAPlayers
          .map((p) => PlayerModel.fromEntity(p))
          .toList(),
      teamBPlayers: match.teamBPlayers
          .map((p) => PlayerModel.fromEntity(p))
          .toList(),
      status: match.status,
      tossWinnerId: match.tossWinnerId,
      tossDecision: match.tossDecision,
      totalOvers: match.totalOvers,
      maxOversPerBowler: match.maxOversPerBowler,
      innings: match.innings.map((i) => InningsModel.fromEntity(i)).toList(),
    );
  }
}
