import 'package:equatable/equatable.dart';
import 'innings.dart';
import 'player.dart';

enum MatchStatus { past, live, future }

enum TossDecision { bat, bowl }

class CricketMatch extends Equatable {
  final String id;
  final String teamAId;
  final String teamBId;
  final String teamAName;
  final String teamBName;
  final List<Player> teamAPlayers;
  final List<Player> teamBPlayers;
  final MatchStatus status;
  final String? tossWinnerId;
  final TossDecision? tossDecision;
  final int totalOvers;
  final int maxOversPerBowler;
  final List<Innings> innings;
  final DateTime? matchDate;

  const CricketMatch({
    required this.id,
    required this.teamAId,
    required this.teamBId,
    required this.teamAName,
    required this.teamBName,
    this.teamAPlayers = const [],
    this.teamBPlayers = const [],
    this.status = MatchStatus.future,
    this.tossWinnerId,
    this.tossDecision,
    required this.totalOvers,
    this.maxOversPerBowler = 0,
    this.innings = const [],
    this.matchDate,
  });

  @override
  List<Object?> get props => [
    id,
    teamAId,
    teamBId,
    teamAName,
    teamBName,
    teamAPlayers,
    teamBPlayers,
    status,
    tossWinnerId,
    tossDecision,
    totalOvers,
    maxOversPerBowler,
    innings,
    matchDate,
  ];

  CricketMatch copyWith({
    String? id,
    String? teamAId,
    String? teamBId,
    String? teamAName,
    String? teamBName,
    List<Player>? teamAPlayers,
    List<Player>? teamBPlayers,
    MatchStatus? status,
    String? tossWinnerId,
    TossDecision? tossDecision,
    int? totalOvers,
    int? maxOversPerBowler,
    List<Innings>? innings,
    DateTime? matchDate,
  }) {
    return CricketMatch(
      id: id ?? this.id,
      teamAId: teamAId ?? this.teamAId,
      teamBId: teamBId ?? this.teamBId,
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      teamAPlayers: teamAPlayers ?? this.teamAPlayers,
      teamBPlayers: teamBPlayers ?? this.teamBPlayers,
      status: status ?? this.status,
      tossWinnerId: tossWinnerId ?? this.tossWinnerId,
      tossDecision: tossDecision ?? this.tossDecision,
      totalOvers: totalOvers ?? this.totalOvers,
      maxOversPerBowler: maxOversPerBowler ?? this.maxOversPerBowler,
      innings: innings ?? this.innings,
      matchDate: matchDate ?? this.matchDate,
    );
  }
}
