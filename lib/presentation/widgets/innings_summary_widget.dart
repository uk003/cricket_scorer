import 'package:flutter/material.dart';
import '../../domain/entities/innings.dart';
import '../../domain/entities/match.dart';
import 'wagon_wheel_widget.dart';

class InningsSummaryWidget extends StatelessWidget {
  final CricketMatch match;
  final Innings innings;
  final VoidCallback onStartNextInnings;

  const InningsSummaryWidget({
    super.key,
    required this.match,
    required this.innings,
    required this.onStartNextInnings,
  });

  @override
  Widget build(BuildContext context) {
    final isFirstInnings = match.innings.length == 1;
    final teamName = innings.battingTeamId == match.teamAId
        ? match.teamAName
        : match.teamBName;

    return Center(
      child: Card(
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Innings Break",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Text(teamName, style: Theme.of(context).textTheme.titleLarge),
              Text(
                "${innings.totalRuns} / ${innings.totalWickets}",
                style: Theme.of(context).textTheme.displayLarge,
              ),
              Text("Overs: ${innings.oversDisplay}"),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.incomplete_circle),
                label: const Text("View Wagon Wheel"),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      content: WagonWheelWidget(balls: innings.balls),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              if (isFirstInnings) ...[
                Text("Target set: ${innings.totalRuns + 1}"),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onStartNextInnings,
                  child: const Text("Start 2nd Innings"),
                ),
              ] else ...[
                const Text("Match Completed (Logic Pending)"),
                // TODO: Match Result display
              ],
            ],
          ),
        ),
      ),
    );
  }
}
