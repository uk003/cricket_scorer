import 'package:equatable/equatable.dart';

class TournamentTeam extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;
  final String? homeGround;
  final double purseBalance;
  final List<String> playerIds;

  const TournamentTeam({
    required this.id,
    required this.name,
    this.logoUrl,
    this.homeGround,
    this.purseBalance = 0.0,
    this.playerIds = const [],
  });

  @override
  List<Object?> get props => [
    id,
    name,
    logoUrl,
    homeGround,
    purseBalance,
    playerIds,
  ];

  TournamentTeam copyWith({
    String? name,
    String? logoUrl,
    String? homeGround,
    double? purseBalance,
    List<String>? playerIds,
  }) {
    return TournamentTeam(
      id: id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      homeGround: homeGround ?? this.homeGround,
      purseBalance: purseBalance ?? this.purseBalance,
      playerIds: playerIds ?? this.playerIds,
    );
  }
}
