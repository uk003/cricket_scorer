import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/score_command.dart';
import '../../domain/entities/innings.dart';
import '../../domain/services/scoring_service.dart';

class MatchController extends StateNotifier<CricketMatch?> {
  final ScoringService _scoringService;

  // Undo stack
  final List<ScoreCommand> _commandHistory = [];
  final List<ScoreCommand> _redoStack = [];

  MatchController(this._scoringService) : super(null);

  void loadMatch(CricketMatch match) {
    state = match;
  }

  Future<void> executeCommand(ScoreCommand command) async {
    if (state == null) return;

    // Clear redo stack on new command
    _redoStack.clear();
    _commandHistory.add(command);

    state = await _scoringService.applyCommand(state!, command);
  }

  Future<void> undo() async {
    if (state == null || _commandHistory.isEmpty) return;

    final lastCommand = _commandHistory.removeLast();
    _redoStack.add(lastCommand);

    state = await _scoringService.undoLastCommand(state!);
  }

  void startNextInnings() {
    if (state == null) return;
    final currentMatch = state!;
    // Basic check: only allow if 1 innings so far (for T20/ODD)
    if (currentMatch.innings.length >= 2) return;

    final previousInnings = currentMatch.innings.last;
    // Simple ID generation, better to use UUID
    final newInningsId =
        "${currentMatch.id}_innings_${currentMatch.innings.length + 1}";

    final newInnings = Innings(
      id: newInningsId,
      battingTeamId: previousInnings.bowlingTeamId,
      bowlingTeamId: previousInnings.battingTeamId,
      target: previousInnings.totalRuns + 1,
    );

    state = currentMatch.copyWith(
      innings: [...currentMatch.innings, newInnings],
    );
    // Note: In a real app, we should save this state to repository immediately
  }
}
