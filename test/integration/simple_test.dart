import 'package:flutter_test/flutter_test.dart';
import 'package:cricket_scorer/domain/services/scoring_service_impl.dart';
import 'package:cricket_scorer/domain/services/commentary_service.dart';
import 'package:cricket_scorer/domain/logic/strike_rotation_manager.dart';
import 'package:cricket_scorer/domain/logic/wicket_handler.dart';
import 'package:cricket_scorer/domain/logic/extra_manager.dart';
import 'package:cricket_scorer/domain/entities/match.dart';

import 'package:cricket_scorer/domain/entities/innings.dart';
import 'package:cricket_scorer/domain/entities/commands/run_command.dart';

void main() {
  test('Simple Scoring Service Test', () async {
    final service = ScoringServiceImpl(
      StrikeRotationManager(),
      WicketHandler(),
      ExtraManager(),
      MockCommentaryService(),
    );

    const match = CricketMatch(
      id: "m1",
      teamAId: "A",
      teamBId: "B",
      teamAName: "A",
      teamBName: "B",
      totalOvers: 5,
      teamAPlayers: const [],
      teamBPlayers: const [],
      status: MatchStatus.live,
      innings: [
        Innings(
          id: "i1",
          battingTeamId: "A",
          bowlingTeamId: "B",
          strikerId: "s1",
          nonStrikerId: "ns1",
          bowlerId: "b1",
        ),
      ],
    );

    final newMatch = await service.applyCommand(
      match,
      const RunCommand(runs: 1, batsmanId: "s1"),
    );

    expect(newMatch.innings.last.totalRuns, 1);
    expect(newMatch.innings.last.strikerId, "ns1");
  });
}
