import 'dart:math';
import '../entities/ball.dart';
import '../entities/innings.dart';
import '../entities/match.dart';
import '../entities/score_command.dart';
import '../entities/commands/run_command.dart';
import '../entities/commands/wicket_command.dart';
import '../entities/commands/extra_command.dart';
import '../logic/strike_rotation_manager.dart';
import '../logic/wicket_handler.dart';
import '../logic/extra_manager.dart';
import 'scoring_service.dart';
import 'commentary_service.dart';

class ScoringServiceImpl implements ScoringService {
  // ignore: unused_field
  final StrikeRotationManager _strikeRotationManager;
  // ignore: unused_field
  final WicketHandler _wicketHandler;
  // ignore: unused_field
  final ExtraManager _extraManager;
  final CommentaryService _commentaryService;

  ScoringServiceImpl(
    this._strikeRotationManager,
    this._wicketHandler,
    this._extraManager,
    this._commentaryService,
  );

  @override
  Future<CricketMatch> applyCommand(
    CricketMatch match,
    ScoreCommand command,
  ) async {
    if (match.innings.isEmpty) return match;

    final currentInningsIndex = match.innings.length - 1;
    final currentInnings = match.innings[currentInningsIndex];

    // Create new ball ID
    final ballId = DateTime.now().millisecondsSinceEpoch.toString();

    Ball newBall;

    // Determine Run Count (Assuming runValue is total physical runs)
    int runsScored = 0;
    if (command is RunCommand) {
      runsScored = command.runs;
    } else if (command is ExtraCommand) {
      // Extra logic needed: Wides usually strictly 1 run but no ball consumed?
      // If wide + runs, usually sent as extras.
      // For strike rotation, we care about *completed runs*.
      // Assume ExtraCommand.runs includes physical runs if any.
      // Actually ExtraCommand usually separates 'extraType' runs and 'additional runs'.
      // Simplified:
      runsScored = command.runs; // If wide + 1, runs=2? or runs=1?
    }

    // Common properties from command
    final fieldX = command.fieldX;
    final fieldY = command.fieldY;
    final pitchZone = command.pitchZone;

    // Calculate Angle & Distance
    double? shotAngle;
    double? shotDist;
    if (fieldX != null && fieldY != null) {
      final dx = fieldX - 0.5;
      final dy = fieldY - 0.5;
      // Distance normalized (0.5 radius = 1.0 distance)
      shotDist = sqrt(dx * dx + dy * dy) * 2;
      // Angle in radians
      shotAngle = atan2(dy, dx);
    }

    // 1. Prepare Ball
    if (command is RunCommand) {
      newBall = Ball(
        id: ballId,
        strikerId: currentInnings.strikerId ?? "unknown",
        nonStrikerId: currentInnings.nonStrikerId ?? "unknown",
        bowlerId: currentInnings.bowlerId ?? "unknown",
        runValue: command.runs,
        fieldX: fieldX,
        fieldY: fieldY,
        pitchZone: pitchZone,
        shotAngle: shotAngle,
        shotDist: shotDist,
      );
    } else if (command is WicketCommand) {
      newBall = Ball(
        id: ballId,
        strikerId: currentInnings.strikerId ?? "unknown",
        nonStrikerId: currentInnings.nonStrikerId ?? "unknown",
        bowlerId: currentInnings.bowlerId ?? "unknown",
        wicketType: command.wicketType,
        fielderId: command.fielderId,
        runValue: command.completedRuns,
        fieldX: fieldX,
        fieldY: fieldY,
        pitchZone: pitchZone,
        shotAngle: shotAngle,
        shotDist: shotDist,
      );
      runsScored = command.completedRuns;
    } else if (command is ExtraCommand) {
      newBall = Ball(
        id: ballId,
        strikerId: currentInnings.strikerId ?? "unknown",
        nonStrikerId: currentInnings.nonStrikerId ?? "unknown",
        bowlerId: currentInnings.bowlerId ?? "unknown",
        extraType: command.extraType,
        runValue: command.runs,
        fieldX: fieldX,
        fieldY: fieldY,
        pitchZone: pitchZone,
        shotAngle: shotAngle,
        shotDist: shotDist,
      );
    } else {
      return match;
    }

    // 2. Generate Commentary & Update Ball
    final commentary = await _commentaryService.generateCommentary(newBall);
    final ballWithCommentary = Ball(
      id: newBall.id,
      strikerId: newBall.strikerId,
      nonStrikerId: newBall.nonStrikerId,
      bowlerId: newBall.bowlerId,
      runValue: newBall.runValue,
      extraType: newBall.extraType,
      wicketType: newBall.wicketType,
      fielderId: newBall.fielderId,
      isFreeHit: newBall.isFreeHit,
      fieldX: newBall.fieldX,
      fieldY: newBall.fieldY,
      pitchZone: newBall.pitchZone,
      shotAngle: newBall.shotAngle,
      shotDist: newBall.shotDist,
      commentary: commentary,
    );

    // 3. Add Ball & Update Stats
    final updatedBalls = List<Ball>.from(currentInnings.balls)
      ..add(ballWithCommentary);

    // Check Over Completion
    final legalBalls = updatedBalls.where((b) => b.isLegalDelivery).length;
    final isOverEnd = legalBalls > 0 && legalBalls % 6 == 0;

    // 3. Update Strike State
    final strikeState = _strikeRotationManager.calculateNextStrikeState(
      currentStrikerId: currentInnings.strikerId ?? "unknown",
      currentNonStrikerId: currentInnings.nonStrikerId ?? "unknown",
      runs: runsScored,
      isOverComplete: isOverEnd,
      isWicket: newBall.isWicket,
      newBatsmanId: command is WicketCommand ? command.nextBatsmanId : null,
      didCross: command is WicketCommand ? command.didCross : false,
      batsmanOutId: command is WicketCommand ? command.batsmanId : null,
    );

    final updatedOverNumber = isOverEnd
        ? (currentInnings.currentOverNumber + 1)
        : currentInnings.currentOverNumber;

    final updatedInnings = currentInnings.copyWith(
      balls: updatedBalls,
      currentOverNumber: updatedOverNumber,
      strikerId: strikeState.strikerId,
      nonStrikerId: strikeState.nonStrikerId,
    );

    final updatedInningsList = List<Innings>.from(match.innings);
    updatedInningsList[currentInningsIndex] = updatedInnings;

    return match.copyWith(innings: updatedInningsList);
  }

  @override
  Future<CricketMatch> undoLastCommand(CricketMatch match) async {
    if (match.innings.isEmpty) return match;

    final currentInningsIndex = match.innings.length - 1;
    final currentInnings = match.innings[currentInningsIndex];
    if (currentInnings.balls.isEmpty) return match;

    final updatedBalls = List<Ball>.from(currentInnings.balls)..removeLast();
    final updatedInnings = currentInnings.copyWith(balls: updatedBalls);

    final updatedInningsList = List<Innings>.from(match.innings);
    updatedInningsList[currentInningsIndex] = updatedInnings;

    return match.copyWith(innings: updatedInningsList);
  }
}
