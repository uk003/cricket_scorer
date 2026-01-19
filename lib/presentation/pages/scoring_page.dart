import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/ball.dart';
import '../../domain/entities/commands/run_command.dart';
import '../../domain/entities/commands/extra_command.dart';
import '../providers.dart';
import '../widgets/cricket_field_widget.dart';
import '../widgets/innings_summary_widget.dart';
import '../widgets/partnership_widget.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/innings.dart';
import '../widgets/pitch_map_widget.dart';
import '../widgets/wicket_selection_sheet.dart';
import 'scorecard_page.dart';

class ScoringPage extends ConsumerStatefulWidget {
  const ScoringPage({super.key});

  @override
  ConsumerState<ScoringPage> createState() => _ScoringPageState();
}

class _ScoringPageState extends ConsumerState<ScoringPage> {
  double? _pendingFieldX;
  double? _pendingFieldY;
  PitchZone _pendingPitchZone = PitchZone.none;

  @override
  Widget build(BuildContext context) {
    final match = ref.watch(matchControllerProvider);

    if (match == null) {
      return const Scaffold(body: Center(child: Text("No Active Match")));
    }

    // Basic Header Data
    final currentInnings = match.innings.isNotEmpty ? match.innings.last : null;
    final totalRuns = currentInnings?.totalRuns ?? 0;
    final totalWickets = currentInnings?.totalWickets ?? 0;
    final overs = currentInnings?.oversDisplay ?? "0.0";
    final battingTeamId = currentInnings?.battingTeamId;
    final battingTeamName = battingTeamId == match.teamAId
        ? match.teamAName
        : (battingTeamId == match.teamBId ? match.teamBName : "Team");
    final bowlingTeamName = battingTeamId == match.teamAId
        ? match.teamBName
        : match.teamAName;

    return Scaffold(
      appBar: AppBar(
        title: Text("$battingTeamName vs $bowlingTeamName"),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: () {
              ref.read(matchControllerProvider.notifier).undo();
            },
          ),
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ScorecardPage(match: match),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Scorecard Header
              Container(
                padding: const EdgeInsets.all(24),
                color: Colors.blueGrey,
                width: double.infinity,
                child: Column(
                  children: [
                    Text(
                      "$totalRuns / $totalWickets",
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Overs: $overs",
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white70,
                      ),
                    ),
                    _buildBatsmenView(match, currentInnings),
                    const SizedBox(height: 16),
                    if (currentInnings != null) ...[
                      _buildRates(match, currentInnings),
                      const SizedBox(height: 8),
                      PartnershipWidget(match: match, innings: currentInnings),
                    ],
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: currentInnings?.balls.length ?? 0,
                  itemBuilder: (context, index) {
                    // Reverse list visual
                    final ballIndex =
                        (currentInnings?.balls.length ?? 0) - 1 - index;
                    final ball = currentInnings!.balls[ballIndex];
                    return ListTile(
                      title: Text("Ball ${ballIndex + 1}"),
                      subtitle: ball.commentary != null
                          ? Text(
                              ball.commentary!,
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.blueGrey,
                              ),
                            )
                          : null,
                      trailing: Text(
                        ball.isWicket ? "WICKET" : "${ball.totalRuns}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ball.isWicket ? Colors.red : Colors.black,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Controls
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _ScoreBtn(3, (r) => _addRuns(ref, r)),
                  _ScoreBtn(4, (r) => _addRuns(ref, r)),
                  _ScoreBtn(6, (r) => _addRuns(ref, r)),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () {
                      if (currentInnings != null &&
                          currentInnings.strikerId != null &&
                          currentInnings.nonStrikerId != null) {
                        _addWicket(
                          context,
                          ref,
                          match,
                          currentInnings.strikerId!,
                          currentInnings.nonStrikerId!,
                        );
                      }
                    },
                    child: const Text("WICKET"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: () => _addExtra(ref, ExtraType.wide),
                    child: const Text("WIDE"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: () => _addExtra(ref, ExtraType.noBall),
                    child: const Text("NO BALL"),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.location_on,
                      color: _pendingFieldX != null
                          ? Colors.green
                          : Colors.grey,
                    ),
                    onPressed: _selectFieldLocation,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.grid_on,
                      color: _pendingPitchZone != PitchZone.none
                          ? Colors.green
                          : Colors.grey,
                    ),
                    onPressed: _selectPitchZone,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),

          if (currentInnings != null &&
              _isInningsComplete(match, currentInnings))
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: InningsSummaryWidget(
                  match: match,
                  innings: currentInnings,
                  onStartNextInnings: () {
                    ref
                        .read(matchControllerProvider.notifier)
                        .startNextInnings();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _isInningsComplete(CricketMatch match, Innings innings) {
    if (innings.totalWickets >= 10) return true;
    if (innings.legalBallsDelivered >= match.totalOvers * 6) return true;
    // Chased target?
    if (match.innings.length == 2 &&
        innings.target > 0 &&
        innings.totalRuns >= innings.target) {
      return true;
    }
    return false;
  }

  void _selectFieldLocation() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => CricketFieldWidget(
        initialX: _pendingFieldX,
        initialY: _pendingFieldY,
        onPositionSelected: (x, y) {
          setState(() {
            _pendingFieldX = x;
            _pendingFieldY = y;
          });
        },
      ),
    );
  }

  void _selectPitchZone() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => PitchMapWidget(
        initialZone: _pendingPitchZone,
        onZoneSelected: (zone) {
          setState(() {
            _pendingPitchZone = zone;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildBatsmenView(dynamic match, dynamic currentInnings) {
    if (currentInnings == null) return const SizedBox.shrink();

    // Helper to find player name
    String getName(String? id) {
      if (id == null) return "-";
      // Check both teams
      try {
        final pA = match.teamAPlayers.firstWhere(
          (p) => p.id == id,
          orElse: () => null,
        );
        if (pA != null) return pA.name;
        final pB = match.teamBPlayers.firstWhere(
          (p) => p.id == id,
          orElse: () => null,
        );
        if (pB != null) return pB.name;
      } catch (e) {
        return "Unknown";
      }
      return "Unknown";
    }

    final strikerName = getName(currentInnings.strikerId);
    final nonStrikerName = getName(currentInnings.nonStrikerId);
    final bowlerName = getName(currentInnings.bowlerId);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Column(
          children: [
            const Text(
              "Striker",
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              strikerName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        Column(
          children: [
            const Text(
              "Bowler",
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              bowlerName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        Column(
          children: [
            const Text(
              "Non-Striker",
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              nonStrikerName,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ],
    );
  }

  void _addRuns(WidgetRef ref, int runs) {
    ref
        .read(matchControllerProvider.notifier)
        .executeCommand(
          RunCommand(
            runs: runs,
            batsmanId: "striker_placeholder",
            fieldX: _pendingFieldX,
            fieldY: _pendingFieldY,
            pitchZone: _pendingPitchZone,
          ),
        );
    _clearPendingLocation();
  }

  Widget _buildRates(CricketMatch match, Innings innings) {
    double? crr;
    if (innings.legalBallsDelivered > 0) {
      crr = (innings.totalRuns / innings.legalBallsDelivered) * 6;
    }

    double? rrr;
    if (match.innings.length == 2 && innings.target > 0) {
      final runsNeeded = innings.target - innings.totalRuns;
      final ballsRemaining =
          (match.totalOvers * 6) - innings.legalBallsDelivered;
      if (ballsRemaining > 0) {
        rrr = (runsNeeded / ballsRemaining) * 6;
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (crr != null)
          Text(
            "CRR: ${crr.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.white),
          ),
        if (rrr != null)
          Text(
            "RRR: ${rrr.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        if (match.innings.length == 2 && innings.target > 0)
          Text(
            "Need ${innings.target - innings.totalRuns} off ${(match.totalOvers * 6) - innings.legalBallsDelivered}",
            style: const TextStyle(color: Colors.yellowAccent),
          ),
      ],
    );
  }

  void _addWicket(
    BuildContext context,
    WidgetRef ref,
    CricketMatch match,
    String strikerId,
    String nonStrikerId,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return WicketSelectionWidget(
          match: match,
          currentStrikerId: strikerId,
          currentNonStrikerId: nonStrikerId,
          fieldX: _pendingFieldX,
          fieldY: _pendingFieldY,
          pitchZone: _pendingPitchZone,
          onConfirmed: (command) {
            ref.read(matchControllerProvider.notifier).executeCommand(command);
          },
        );
      },
    );
    _clearPendingLocation();
  }

  void _addExtra(WidgetRef ref, ExtraType type) {
    ref
        .read(matchControllerProvider.notifier)
        .executeCommand(
          ExtraCommand(
            extraType: type,
            runs: 1,
            fieldX: _pendingFieldX,
            fieldY: _pendingFieldY,
            pitchZone: _pendingPitchZone,
          ),
        );
    _clearPendingLocation();
  }

  void _clearPendingLocation() {
    if (_pendingFieldX != null || _pendingPitchZone != PitchZone.none) {
      setState(() {
        _pendingFieldX = null;
        _pendingFieldY = null;
        _pendingPitchZone = PitchZone.none;
      });
    }
  }
}

class _ScoreBtn extends StatelessWidget {
  final int runs;
  final Function(int) onPressed;
  const _ScoreBtn(this.runs, this.onPressed);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => onPressed(runs),
      child: Text("$runs"),
    );
  }
}
