import 'package:flutter/material.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/innings.dart';
import '../../domain/entities/ball.dart';
import '../../domain/entities/player.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../widgets/run_rate_graph_widget.dart';
import '../widgets/manhattan_chart_widget.dart';

class ScorecardPage extends StatelessWidget {
  final CricketMatch match;

  const ScorecardPage({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final screenshotController = ScreenshotController();

    return DefaultTabController(
      length: match.innings.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Scorecard"),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () async {
                final image = await screenshotController.capture();
                if (image != null) {
                  final directory = await getApplicationDocumentsDirectory();
                  final imagePath = await File(
                    '${directory.path}/scorecard.png',
                  ).create();
                  await imagePath.writeAsBytes(image);
                  await Share.shareXFiles([
                    XFile(imagePath.path),
                  ], text: 'Check out this match scorecard!');
                }
              },
            ),
          ],
          bottom: TabBar(
            tabs: match.innings.map((inn) {
              final teamName = inn.battingTeamId == match.teamAId
                  ? match.teamAName
                  : match.teamBName;
              return Tab(text: teamName);
            }).toList(),
          ),
        ),
        body: Screenshot(
          controller: screenshotController,
          child: TabBarView(
            children: match.innings.map((inn) {
              return _InningsScorecard(match: match, innings: inn);
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _InningsScorecard extends StatelessWidget {
  final CricketMatch match;
  final Innings innings;

  const _InningsScorecard({required this.match, required this.innings});

  @override
  Widget build(BuildContext context) {
    final battingTeamPlayers = innings.battingTeamId == match.teamAId
        ? match.teamAPlayers
        : match.teamBPlayers;

    // We need to calculate stats from balls
    final battingStats = _calculateBattingStats(innings, battingTeamPlayers);
    final bowlingStats = _calculateBowlingStats(innings);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header (Total)
        Text(
          "${innings.totalRuns}/${innings.totalWickets} (${innings.oversDisplay})",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        const Text("Batting", style: TextStyle(fontWeight: FontWeight.bold)),
        const Divider(),
        _buildBattingTable(battingStats),
        const SizedBox(height: 24),
        const Text("Bowling", style: TextStyle(fontWeight: FontWeight.bold)),
        const Divider(),
        _buildBowlingTable(bowlingStats),
        const SizedBox(height: 24),
        const Text(
          "Fall of Wickets",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        // TODO: Implement FOW
        const SizedBox(height: 24),
        const Text(
          "Run Rate Graph",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const Divider(),
        SizedBox(height: 300, child: RunRateGraphWidget(innings: innings)),
        const SizedBox(height: 24),
        const Text(
          "Runs Per Over",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const Divider(),
        SizedBox(height: 300, child: ManhattanChartWidget(innings: innings)),
      ],
    );
  }

  Widget _buildBattingTable(List<_BatsmanStats> stats) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3), // Name
        1: FlexColumnWidth(1), // R
        2: FlexColumnWidth(1), // B
        3: FlexColumnWidth(1), // 4s
        4: FlexColumnWidth(1), // 6s
        5: FlexColumnWidth(1.5), // SR
      },
      children: [
        const TableRow(
          children: [
            Text("Batter"),
            Text("R", style: TextStyle(fontWeight: FontWeight.bold)),
            Text("B"),
            Text("4s"),
            Text("6s"),
            Text("SR"),
          ],
        ),
        ...stats.map(
          (s) => TableRow(
            children: [
              Text(
                s.playerName,
                style: s.isOut ? const TextStyle(color: Colors.red) : null,
              ),
              Text(
                "${s.runs}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text("${s.balls}"),
              Text("${s.fours}"),
              Text("${s.sixes}"),
              Text(s.strikeRate),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBowlingTable(List<_BowlerStats> stats) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3), // Name
        1: FlexColumnWidth(1), // O
        2: FlexColumnWidth(1), // M
        3: FlexColumnWidth(1), // R
        4: FlexColumnWidth(1), // W
        5: FlexColumnWidth(1.5), // Econ
      },
      children: [
        const TableRow(
          children: [
            Text("Bowler"),
            Text("O"),
            Text("M"),
            Text("R"),
            Text("W", style: TextStyle(fontWeight: FontWeight.bold)),
            Text("Econ"),
          ],
        ),
        ...stats.map(
          (s) => TableRow(
            children: [
              Text(s.playerName),
              Text(s.overs),
              Text("${s.maidens}"),
              Text("${s.runs}"),
              Text(
                "${s.wickets}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(s.economy),
            ],
          ),
        ),
      ],
    );
  }

  List<_BatsmanStats> _calculateBattingStats(
    Innings inn,
    List<Player> players,
  ) {
    final Map<String, _BatsmanStats> statsMap = {};

    // Initialize for all players (or just those who batted?)
    // Typically scorecard shows those who batted or DNB.
    // simpler: iterate balls to find batters.

    for (var ball in inn.balls) {
      // Striker
      statsMap.putIfAbsent(
        ball.strikerId,
        () => _BatsmanStats(ball.strikerId, _getName(ball.strikerId, players)),
      );
      final scorer = statsMap[ball.strikerId]!;

      if (ball.isLegalDelivery || ball.extraType == ExtraType.noBall) {
        scorer.balls++;
      }

      if (ball.extraType == ExtraType.none ||
          ball.extraType == ExtraType.noBall) {
        // Runs off bat
        scorer.runs += ball.runValue;
        if (ball.runValue == 4) scorer.fours++;
        if (ball.runValue == 6) scorer.sixes++;
      }

      // Wickets
      if (ball.isWicket) {
        // Who got out?
        // If wicket type is run out, it might be non-striker
        // We need 'batsmanDismissedId' on Ball really, or infer from next ball.
        // Infer from `wicketHandler` logic... but here we just have balls.
        // We can check if `ball.wicketType` implies striker out.
        // Most wickets are striker. Run out is tricky without extra data.
        // Assuming striker for V0 unless we check who is missing next.
        // Actually, `WicketCommand` had `batsmanId`. Does `Ball` have it?
        // `Ball` doesn't explicitly store `dismissedPlayerId` in my entity definition!
        // That's a gap in `Ball` entity for Scorecard reconstruction.
        // Just mark striker as out for now if isWicket, unless runout logic was strictly saved.
        // Wait, `Ball` DOES NOT have `dismissedPlayerId`.
        if (ball.wicketType != WicketType.runOut) {
          scorer.isOut = true;
        }
      }

      // Add Non-Striker just to have them in list if they haven't faced a ball?
      statsMap.putIfAbsent(
        ball.nonStrikerId,
        () => _BatsmanStats(
          ball.nonStrikerId,
          _getName(ball.nonStrikerId, players),
        ),
      );
    }

    return statsMap.values.toList();
  }

  String _getName(String id, List<Player> players) {
    return players
        .firstWhere(
          (p) => p.id == id,
          orElse: () => Player(id: id, name: "Unknown"),
        )
        .name;
  }

  List<_BowlerStats> _calculateBowlingStats(Innings inn) {
    final Map<String, _BowlerStats> stats = {};
    final bowlingTeamPlayers = match.teamAId == inn.bowlingTeamId
        ? match.teamAPlayers
        : match.teamBPlayers;

    for (var ball in inn.balls) {
      final bowlerName = bowlingTeamPlayers
          .firstWhere(
            (p) => p.id == ball.bowlerId,
            orElse: () => Player(id: ball.bowlerId, name: "Unknown"),
          )
          .name;

      stats.putIfAbsent(
        ball.bowlerId,
        () => _BowlerStats(ball.bowlerId, bowlerName),
      );

      final s = stats[ball.bowlerId]!;
      if (ball.isLegalDelivery) {
        s.legalBalls++;
      }
      if (ball.extraType == ExtraType.wide ||
          ball.extraType == ExtraType.noBall) {
        s.runs += 1 + ball.runValue;
      } else {
        if (ball.extraType == ExtraType.none) {
          s.runs += ball.runValue;
        }
      }

      if (ball.isWicket && ball.wicketType != WicketType.runOut) {
        s.wickets++;
      }
    }
    return stats.values.toList();
  }
}

class _BatsmanStats {
  final String playerId;
  final String playerName;
  int runs = 0;
  int balls = 0;
  int fours = 0;
  int sixes = 0;
  bool isOut = false;

  _BatsmanStats(this.playerId, this.playerName);

  String get strikeRate =>
      balls > 0 ? ((runs / balls) * 100).toStringAsFixed(1) : "0.0";
}

class _BowlerStats {
  final String playerId;
  final String playerName;
  int legalBalls = 0;
  int maidens = 0; // Hard to calc without over-by-over grouping
  int runs = 0;
  int wickets = 0;

  _BowlerStats(this.playerId, this.playerName);

  String get overs => "${legalBalls ~/ 6}.${legalBalls % 6}";
  String get economy =>
      legalBalls > 0 ? ((runs / legalBalls) * 6).toStringAsFixed(2) : "0.0";
}
