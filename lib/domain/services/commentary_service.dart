import '../entities/ball.dart';

abstract class CommentaryService {
  Future<String> generateCommentary(Ball ball);
}

class MockCommentaryService implements CommentaryService {
  @override
  Future<String> generateCommentary(Ball ball) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (ball.isWicket) {
      return "OUT! What a delivery! The batsman had no answer to that one.";
    }

    if (ball.runValue >= 6) {
      return "MASSIVE! That has gone all the way for six!";
    }

    if (ball.runValue >= 4) {
      return "Beautifully timed shot for four runs.";
    }

    if (ball.runValue == 0) {
      return "Good defensive push, straight to the fielder. No run.";
    }

    return "Nicely played for ${ball.runValue} runs.";
  }
}
