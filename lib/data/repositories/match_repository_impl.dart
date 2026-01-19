import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/match.dart';
import '../../domain/repositories/match_repository.dart';
import '../models/match_model.dart';
import '../models/ball_model.dart';

class MatchRepositoryImpl implements MatchRepository {
  final FirebaseFirestore _firestore;

  MatchRepositoryImpl(this._firestore);

  @override
  Future<void> createMatch(CricketMatch match) async {
    final matchModel = MatchModel.fromEntity(match);
    await _firestore
        .collection('matches')
        .doc(match.id)
        .set(matchModel.toJson());
  }

  @override
  Future<CricketMatch?> getMatch(String matchId) async {
    final doc = await _firestore.collection('matches').doc(matchId).get();
    if (doc.exists && doc.data() != null) {
      return MatchModel.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Stream<CricketMatch?> watchMatch(String matchId) {
    return _firestore.collection('matches').doc(matchId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return MatchModel.fromJson(doc.data()!);
      }
      return null;
    });
  }

  @override
  Future<void> updateMatch(CricketMatch match) async {
    // 1. Update Match Document (Aggregate fields)
    final matchModel = MatchModel.fromEntity(match);

    final batch = _firestore.batch();
    final matchRef = _firestore.collection('matches').doc(match.id);

    // Update match aggregate
    batch.set(matchRef, matchModel.toJson());

    // 2. Add New Balls to Sub-collection
    for (var innings in match.innings) {
      final inningsBallsRef = matchRef
          .collection('innings')
          .doc(innings.id)
          .collection('balls');

      for (var ball in innings.balls) {
        final ballModel = BallModel.fromEntity(ball);
        batch.set(inningsBallsRef.doc(ball.id), ballModel.toJson());
      }
    }

    await batch.commit();
  }
}
