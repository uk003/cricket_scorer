import 'package:equatable/equatable.dart';

class PointsTableEntry extends Equatable {
  final String teamId;
  final int played;
  final int won;
  final int lost;
  final int tied;
  final int noResult;
  final double netRunRate;
  final int points;

  const PointsTableEntry({
    required this.teamId,
    this.played = 0,
    this.won = 0,
    this.lost = 0,
    this.tied = 0,
    this.noResult = 0,
    this.netRunRate = 0.0,
    this.points = 0,
  });

  @override
  List<Object?> get props => [
    teamId,
    played,
    won,
    lost,
    tied,
    noResult,
    netRunRate,
    points,
  ];

  PointsTableEntry copyWith({
    int? played,
    int? won,
    int? lost,
    int? tied,
    int? noResult,
    double? netRunRate,
    int? points,
  }) {
    return PointsTableEntry(
      teamId: teamId,
      played: played ?? this.played,
      won: won ?? this.won,
      lost: lost ?? this.lost,
      tied: tied ?? this.tied,
      noResult: noResult ?? this.noResult,
      netRunRate: netRunRate ?? this.netRunRate,
      points: points ?? this.points,
    );
  }
}
