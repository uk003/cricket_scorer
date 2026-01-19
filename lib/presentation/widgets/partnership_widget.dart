import 'package:flutter/material.dart';
import '../../domain/entities/innings.dart';
import '../../domain/entities/match.dart'; // For Player name lookup

class PartnershipWidget extends StatelessWidget {
  final CricketMatch match;
  final Innings innings;

  const PartnershipWidget({
    super.key,
    required this.match,
    required this.innings,
  });

  @override
  Widget build(BuildContext context) {
    if (innings.balls.isEmpty) return const SizedBox.shrink();

    // 1. Find start of partnership (after last wicket)
    int lastWicketIndex = -1;
    for (int i = innings.balls.length - 1; i >= 0; i--) {
      if (innings.balls[i].isWicket) {
        lastWicketIndex = i;
        break;
      }
    }

    // 2. Calculate
    int partnershipRuns = 0;
    int partnershipBalls = 0;
    final ballsInPartnership = innings.balls.sublist(lastWicketIndex + 1);

    // Track individual contributions
    // We need current striker/non-striker IDs to bucket them
    final strikerId = innings.strikerId;
    final nonStrikerId = innings.nonStrikerId;

    if (strikerId == null || nonStrikerId == null) {
      return const SizedBox.shrink(); // Can't show breakdown
    }

    int runsA = 0; // Striker
    int ballsA = 0;
    int runsB = 0; // Non-Striker
    int ballsB = 0;

    for (final ball in ballsInPartnership) {
      partnershipRuns += ball.totalRuns;

      if (ball.isLegalDelivery) {
        partnershipBalls++;
      }

      // Individual stats logic (Simplified)
      if (ball.strikerId == strikerId) {
        if (ball.isLegalDelivery) ballsA++;
        runsA += ball.runValue;
      } else if (ball.strikerId == nonStrikerId) {
        if (ball.isLegalDelivery) ballsB++;
        runsB += ball.runValue;
      } else {
        // Maybe previous rotation? Partnership players might swap ends or change?
        // In current partnership, players are fixed until wicket or retire.
        // If ball.strikerId matches neither, maybe the partnership involves old players?
        // But "Current Partnership" implies current pair.
        // Wait, if last wicket happened, the NEW batsman + OLD batsman form partnership.
        // All balls since then MUST involve one of these two as striker.
        // Unless `strikerId` in ball is recorded correctly.
      }

      // Extras in partnership (Wide/NB/Byes)
      // Usually partnership runs include extras.
    }

    return Card(
      color: Colors.blueGrey.shade900,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              "Partnership: $partnershipRuns ($partnershipBalls)",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${_getName(strikerId)}: $runsA ($ballsA)",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(width: 16),
                Text(
                  "${_getName(nonStrikerId)}: $runsB ($ballsB)",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getName(String id) {
    try {
      final p = match.teamAPlayers
          .followedBy(match.teamBPlayers)
          .firstWhere((p) => p.id == id);
      return p.name;
    } catch (e) {
      return "Unknown";
    }
  }
}
