class SponsorService {
  Future<List<Sponsor>> getSponsors(String tournamentId) async {
    // Fetch from Firestore
    return [
      Sponsor(
        id: '1',
        name: 'Local Gym',
        logoUrl: 'https://example.com/logo1.png',
        type: SponsorType.banner,
      ),
      Sponsor(
        id: '2',
        name: 'Tech Store',
        logoUrl: 'https://example.com/logo2.png',
        type: SponsorType.popup,
      ),
    ];
  }
}

class Sponsor {
  final String id;
  final String name;
  final String logoUrl;
  final SponsorType type;

  Sponsor({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.type,
  });
}

enum SponsorType { banner, popup, video }
