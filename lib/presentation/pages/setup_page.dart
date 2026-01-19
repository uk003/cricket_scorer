import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/innings.dart';
import 'scoring_page.dart';

class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _teamAController = TextEditingController();
  final _teamBController = TextEditingController();
  final _oversController = TextEditingController(text: "20");

  void _startMatch() {
    if (_formKey.currentState!.validate()) {
      final teamA = _teamAController.text;
      final teamB = _teamBController.text;
      final overs = int.parse(_oversController.text);

      final matchId = DateTime.now().millisecondsSinceEpoch.toString();

      final newMatch = CricketMatch(
        id: matchId,
        teamAId: teamA, // Using name as ID for simplicity
        teamBId: teamB,
        teamAName: teamA,
        teamBName: teamB,
        totalOvers: overs,
        status: MatchStatus.toss,
        innings: [
          Innings(
            id: "${matchId}_1",
            battingTeamId: teamA, // Placeholder, depends on toss
            bowlingTeamId: teamB,
          ),
        ],
      );

      ref.read(matchControllerProvider.notifier).loadMatch(newMatch);
      // In real app, create in Firestore via provider logic

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const ScoringPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Match Setup")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _teamAController,
                decoration: const InputDecoration(labelText: "Team A Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _teamBController,
                decoration: const InputDecoration(labelText: "Team B Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _oversController,
                decoration: const InputDecoration(labelText: "Overs"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _startMatch,
                child: const Text("Start Match / Toss"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
