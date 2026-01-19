import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/logic/strike_rotation_manager.dart';
import '../../domain/logic/wicket_handler.dart';
import '../../domain/logic/extra_manager.dart';
import 'controllers/match_controller.dart';
import '../domain/entities/match.dart';

import '../domain/services/scoring_service.dart';
import '../domain/services/scoring_service_impl.dart';
import '../domain/services/commentary_service.dart';

// Logic Providers
final strikeRotationManagerProvider = Provider(
  (ref) => StrikeRotationManager(),
);
final wicketHandlerProvider = Provider((ref) => WicketHandler());
final extraManagerProvider = Provider((ref) => ExtraManager());

final commentaryServiceProvider = Provider<CommentaryService>((ref) {
  return MockCommentaryService();
});

final scoringServiceProvider = Provider<ScoringService>((ref) {
  return ScoringServiceImpl(
    ref.watch(strikeRotationManagerProvider),
    ref.watch(wicketHandlerProvider),
    ref.watch(extraManagerProvider),
    ref.watch(commentaryServiceProvider),
  );
});

// State Provider
final matchControllerProvider =
    StateNotifierProvider<MatchController, CricketMatch?>((ref) {
      return MatchController(ref.watch(scoringServiceProvider));
    });

// Firebase Provider (Mockable)
final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);
