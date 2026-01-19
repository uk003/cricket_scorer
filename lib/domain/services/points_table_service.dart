import '../entities/match.dart';
import '../entities/points_table_entry.dart';
import '../entities/innings.dart';

class PointsTableService {
  /// Calculates the Points Table for a list of teams based on completed matches.
  List<PointsTableEntry> calculatePointsTable(
    List<CricketMatch> matches,
    List<String> teamIds,
  ) {
    // Initialize entries
    final Map<String, PointsTableEntry> table = {
      for (var id in teamIds) id: PointsTableEntry(teamId: id),
    };

    // Calculate details for each team
    final Map<String, _TeamStats> stats = {
      for (var id in teamIds) id: _TeamStats(),
    };

    for (var match in matches) {
      if (match.status != MatchStatus.past) continue;

      // Determine result
      // Assuming match as a 'winnerId' or infer from score?
      // CricketMatch entity doesn't have a direct 'winnerId' field in its definition yet!
      // We need to infer winner from innings.
      // This logic is usually in 'MatchController', but needed here.

      final winnerId = _determineWinner(match);
      final isTie = _isTie(match);
      const isNoResult = false; // Add logic if needed

      if (isNoResult) {
        _updateStats(match.teamAId, stats, result: _MatchResult.noResult);
        _updateStats(match.teamBId, stats, result: _MatchResult.noResult);
      } else if (isTie) {
        _updateStats(match.teamAId, stats, result: _MatchResult.tie);
        _updateStats(match.teamBId, stats, result: _MatchResult.tie);
      } else if (winnerId != null) {
        final loserId = winnerId == match.teamAId
            ? match.teamBId
            : match.teamAId;
        _updateStats(winnerId, stats, result: _MatchResult.win);
        _updateStats(loserId, stats, result: _MatchResult.loss);
      }

      // NRR Stats
      // We need runs scored, overs faced, runs conceded, overs bowled for EACH team.
      // Iterate innings.
      for (var inn in match.innings) {
        _updateNRRStats(inn, stats[inn.battingTeamId]!, isBatting: true);
        _updateNRRStats(inn, stats[inn.bowlingTeamId]!, isBatting: false);
      }
    }

    // Convert stats to PointsTableEntry
    return table.keys.map((teamId) {
      final s = stats[teamId]!;
      final points = (s.won * 2) + (s.tied * 1) + (s.noResult * 1);

      double battingRunRate = s.oversFaced > 0
          ? s.runsScored / s.oversFaced
          : 0;
      double bowlingRunRate = s.oversBowled > 0
          ? s.runsConceded / s.oversBowled
          : 0;
      double nrr = battingRunRate - bowlingRunRate;

      return PointsTableEntry(
        teamId: teamId,
        played: s.played,
        won: s.won,
        lost: s.lost,
        tied: s.tied,
        noResult: s.noResult,
        points: points,
        netRunRate: double.parse(nrr.toStringAsFixed(3)),
      );
    }).toList()..sort((a, b) {
      // Sort by Points desc, then NRR desc
      if (b.points != a.points) return b.points.compareTo(a.points);
      return b.netRunRate.compareTo(a.netRunRate);
    });
  }

  void _updateStats(
    String teamId,
    Map<String, _TeamStats> stats, {
    required _MatchResult result,
  }) {
    if (!stats.containsKey(teamId)) return;
    final s = stats[teamId]!;
    s.played++;
    switch (result) {
      case _MatchResult.win:
        s.won++;
        break;
      case _MatchResult.loss:
        s.lost++;
        break;
      case _MatchResult.tie:
        s.tied++;
        break;
      case _MatchResult.noResult:
        s.noResult++;
        break;
    }
  }

  void _updateNRRStats(Innings inn, _TeamStats s, {required bool isBatting}) {
    // If batting, add runs scored and overs faced
    if (isBatting) {
      s.runsScored += inn.totalRuns;
      // If All Out logic needed, requires refactor.
      s.oversFaced += _parseOvers(inn.oversDisplay);
    } else {
      // If bowling, add runs conceded and overs bowled
      s.runsConceded += inn.totalRuns;
      s.oversBowled += _parseOvers(inn.oversDisplay);
    }
  }

  double _parseOvers(String oversDisplay) {
    if (!oversDisplay.contains('.')) {
      return double.tryParse(oversDisplay) ?? 0.0;
    }
    final parts = oversDisplay.split('.');
    final overs = int.parse(parts[0]);
    final balls = int.parse(parts[1]);
    return overs + (balls / 6.0);
  }

  String? _determineWinner(CricketMatch match) {
    // Basic logic: Team with more runs wins.
    // If tied, return null (tie).
    // match.innings[0] vs match.innings[1] logic.
    if (match.innings.length < 2) return null;
    final scoreA = match.innings
        .firstWhere((i) => i.battingTeamId == match.teamAId)
        .totalRuns;
    final scoreB = match.innings
        .firstWhere((i) => i.battingTeamId == match.teamBId)
        .totalRuns;
    if (scoreA > scoreB) return match.teamAId;
    if (scoreB > scoreA) return match.teamBId;
    return null;
  }

  bool _isTie(CricketMatch match) {
    if (match.innings.length < 2) return false;
    final scoreA = match.innings
        .firstWhere((i) => i.battingTeamId == match.teamAId)
        .totalRuns;
    final scoreB = match.innings
        .firstWhere((i) => i.battingTeamId == match.teamBId)
        .totalRuns;
    return scoreA == scoreB;
  }
}

class _TeamStats {
  int played = 0;
  int won = 0;
  int lost = 0;
  int tied = 0;
  int noResult = 0;

  int runsScored = 0;
  double oversFaced = 0.0;
  int runsConceded = 0;
  double oversBowled = 0.0;
}

enum _MatchResult { win, loss, tie, noResult }
