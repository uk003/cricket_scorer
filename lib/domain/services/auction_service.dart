import '../entities/player.dart';

class AuctionService {
  // In a real app, this would interact with Firebase Realtime Database

  Stream<AuctionState> get auctionStream async* {
    yield AuctionState.initial();
  }

  Future<void> placeBid(String teamId, double amount) async {
    // Logic: Updates Firebase '/auctions/{id}/currentBid'
    print("Bid placed by $teamId: $amount");
  }

  Future<void> sellPlayer(
    String playerId,
    String teamId,
    double finalPrice,
  ) async {
    // Logic:
    // 1. Assign player to team in Firestore.
    // 2. Deduct purse balance from Team.
    // 3. Reset auction state.
    print("Player $playerId sold to $teamId for $finalPrice");
  }
}

class AuctionState {
  final Player? currentPlayer;
  final double currentBid;
  final String? currentBidderId;
  final List<String> bidHistory;

  AuctionState({
    this.currentPlayer,
    this.currentBid = 0,
    this.currentBidderId,
    this.bidHistory = const [],
  });

  factory AuctionState.initial() => AuctionState();
}
