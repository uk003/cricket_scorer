import '../entities/match.dart';

abstract class MatchRepository {
  Future<void> createMatch(CricketMatch match);
  Future<CricketMatch?> getMatch(String matchId);
  Stream<CricketMatch?> watchMatch(String matchId);
  Future<void> updateMatch(CricketMatch match);
}
