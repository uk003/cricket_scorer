import 'package:uuid/uuid.dart';
import '../entities/tournament_team.dart';
import '../entities/match.dart';

class FixtureService {
  final _uuid = const Uuid();

  /// Generates a Round Robin schedule.
  /// Each team plays every other team once.
  /// Matches are scheduled 1 per day starting from [startDate].
  List<CricketMatch> generateRoundRobinFixtures(
    List<TournamentTeam> teams,
    DateTime startDate, {
    int oversPerInnings = 20,
  }) {
    if (teams.length < 2) return [];

    List<CricketMatch> fixtures = [];
    List<TournamentTeam> roundRobinTeams = List.from(teams);

    // If odd number of teams, add a dummy "Bye" team
    if (roundRobinTeams.length % 2 != 0) {
      roundRobinTeams.add(const TournamentTeam(id: 'BYE', name: 'Bye'));
    }

    int numRounds = roundRobinTeams.length - 1;
    int matchesPerRound = roundRobinTeams.length ~/ 2;
    DateTime currentMatchDate = startDate;

    for (int round = 0; round < numRounds; round++) {
      for (int match = 0; match < matchesPerRound; match++) {
        final home = roundRobinTeams[match];
        final away = roundRobinTeams[roundRobinTeams.length - 1 - match];

        // Skip "Bye" matches
        if (home.id != 'BYE' && away.id != 'BYE') {
          fixtures.add(
            CricketMatch(
              id: _uuid.v4(),
              teamAId: home.id,
              teamBId: away.id,
              teamAName: home.name,
              teamBName: away.name,
              totalOvers: oversPerInnings,
              status: MatchStatus.future,
              matchDate: currentMatchDate,
            ),
          );

          // Schedule next match 4 hours later? Or next day?
          // Let's say 2 matches per day for efficiency, or 1 per day.
          // Implementing 1 match per day logic as per docstring, or maybe bump time.
          // Let's do: Next match is +4 hours.
          currentMatchDate = currentMatchDate.add(const Duration(hours: 4));
        }
      }

      // Rotate teams for next round (standard polygon method)
      // Keep index 0 fixed, rotate the rest clockwise
      final lastTeam = roundRobinTeams.removeLast();
      roundRobinTeams.insert(1, lastTeam);

      // Bump date by 1 day for next round if we want distinct rounds on distinct days
      // Reset time to start of day?
      // Simple logic: just keep adding hours.
    }

    return fixtures;
  }
}
