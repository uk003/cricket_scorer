import 'package:flutter_test/flutter_test.dart';
import 'package:cricket_scorer/domain/entities/match.dart';
import 'package:cricket_scorer/domain/entities/player.dart';
import 'package:cricket_scorer/domain/entities/innings.dart';
import 'package:cricket_scorer/domain/entities/commands/run_command.dart';
import 'package:cricket_scorer/domain/entities/commands/wicket_command.dart';
import 'package:cricket_scorer/domain/entities/ball.dart';
import 'package:cricket_scorer/domain/services/scoring_service_impl.dart';
import 'package:cricket_scorer/presentation/controllers/match_controller.dart';
import 'package:cricket_scorer/domain/repositories/match_repository.dart';
import 'package:cricket_scorer/domain/logic/strike_rotation_manager.dart';
import 'package:cricket_scorer/domain/logic/wicket_handler.dart';
import 'package:cricket_scorer/domain/logic/extra_manager.dart';
import 'package:cricket_scorer/domain/services/commentary_service.dart';

class FakeMatchRepository implements MatchRepository {
  CricketMatch? _match;

  @override
  Future<void> saveMatch(CricketMatch match) async {
    _match = match;
  }

  @override
  Future<CricketMatch?> getMatch(String id) async {
    return _match;
  }

  @override
  Stream<CricketMatch?> watchMatch(String id) {
    return Stream.value(_match);
  }

  @override
  Future<void> createMatch(CricketMatch match) async {
    _match = match;
  }

  @override
  Future<void> updateMatch(CricketMatch match) async {
    _match = match;
  }
}

void main() {
  late FakeMatchRepository mockRepo;
  late ScoringServiceImpl scoringService;
  late MatchController controller;

  setUp(() {
    mockRepo = FakeMatchRepository();

    // Instantiate real logic managers
    final strikeManager = StrikeRotationManager();
    final wicketHandler = WicketHandler();
    final extraManager = ExtraManager();

    scoringService = ScoringServiceImpl(
      strikeManager,
      wicketHandler,
      extraManager,
      MockCommentaryService(),
    );
    controller = MatchController(scoringService);
  });

  test('Full Match Flow Integration Test', () async {
    // 1. Setup Match
    final teamA = [
      const Player(id: 'a1', name: 'Player A1'),
      const Player(id: 'a2', name: 'Player A2'),
      const Player(id: 'a3', name: 'Player A3'),
    ];
    final teamB = [
      const Player(id: 'b1', name: 'Player B1'),
      const Player(id: 'b2', name: 'Player B2'),
    ];

    final match = CricketMatch(
      id: 'test_match',
      teamAId: 'team_a',
      teamBId: 'team_b',
      teamAName: 'Team A',
      teamBName: 'Team B',
      totalOvers: 2,
      teamAPlayers: teamA,
      teamBPlayers: teamB,
      status: MatchStatus.live,
      innings: const [], // Empty initially
    );

    // Load Match
    controller.loadMatch(match);

    // Create first innings manually
    const innings1 = Innings(
      id: 'inn_1',
      battingTeamId: 'team_a',
      bowlingTeamId: 'team_b',
      strikerId: 'a1',
      nonStrikerId: 'a2',
      bowlerId: 'b1',
    );

    final matchWithInnings = match.copyWith(
      innings: [innings1],
      teamAId: 'team_a', // Ensure IDs match for logic
      teamBId: 'team_b',
    );
    controller.loadMatch(matchWithInnings);

    // 2. Score Runs
    // Ball 1: 1 Run
    await controller.executeCommand(
      const RunCommand(runs: 1, batsmanId: 'a1', fieldX: 0.5, fieldY: 0.5),
    );

    expect(controller.state!.innings.last.totalRuns, 1);
    expect(controller.state!.innings.last.balls.length, 1);
    expect(controller.state!.innings.last.strikerId, 'a2'); // Strikes rotated

    // 3. Wicket
    // Ball 2: Wicket (Caught)
    // Striker is now 'a2'
    await controller.executeCommand(
      const WicketCommand(
        wicketType: WicketType.caught,
        batsmanId: 'a2',
        fielderId: 'b1',
        nextBatsmanId: 'a3',
        fieldX: 0.2,
        fieldY: 0.2,
      ),
    );

    expect(controller.state!.innings.last.totalWickets, 1);
    expect(controller.state!.innings.last.balls.length, 2);
    expect(controller.state!.innings.last.strikerId, 'a3');

    // 4. Start 2nd Innings
    controller.startNextInnings();

    expect(controller.state!.innings.length, 2);
    final inn2 = controller.state!.innings.last;
    expect(inn2.target, 2); // 1 run + 1 = 2 target
    expect(inn2.battingTeamId, 'team_b');
  });
}
