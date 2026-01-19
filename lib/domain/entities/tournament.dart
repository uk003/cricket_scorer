import 'package:equatable/equatable.dart';

enum TournamentFormat { roundRobin, knockout, groupStage }

enum TournamentStatus { upcoming, active, completed }

class Tournament extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;
  final DateTime startDate;
  final DateTime? endDate;
  final TournamentFormat format;
  final TournamentStatus status;
  final List<String> teamIds;

  const Tournament({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    this.logoUrl,
    this.format = TournamentFormat.roundRobin,
    this.status = TournamentStatus.upcoming,
    this.teamIds = const [],
  });

  @override
  List<Object?> get props => [
    id,
    name,
    logoUrl,
    startDate,
    endDate,
    format,
    status,
    teamIds,
  ];
}
