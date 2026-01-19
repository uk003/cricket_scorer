import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/player.dart';
import '../providers.dart';
import 'scoring_page.dart';

class MatchSetupScreen extends ConsumerStatefulWidget {
  const MatchSetupScreen({super.key});

  @override
  ConsumerState<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends ConsumerState<MatchSetupScreen> {
  int _currentStep = 0;

  // Form Controllers
  final _teamANameController = TextEditingController(text: "Team A");
  final _teamBNameController = TextEditingController(text: "Team B");
  final _oversController = TextEditingController(text: "20");

  // Players Data
  List<Player> _teamAPlayers = [];
  List<Player> _teamBPlayers = [];

  // Toss Data
  String? _tossWinner; // 'A' or 'B'
  TossDecision _tossDecision = TossDecision.bat;

  @override
  void initState() {
    super.initState();
    _initializeDefaultPlayers();
  }

  void _initializeDefaultPlayers() {
    _teamAPlayers = List.generate(
      11,
      (i) => const Player(id: "a_\$i", name: "Player A\${i+1}"),
    );
    _teamBPlayers = List.generate(
      11,
      (i) => const Player(id: "b_\$i", name: "Player B\${i+1}"),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Match Setup")),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: _nextStep,
        onStepCancel: _prevStep,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Row(
              children: [
                FilledButton(
                  onPressed: details.onStepContinue,
                  child: Text(_currentStep == 2 ? "Start Match" : "Next"),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text("Back"),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text("Teams"),
            isActive: _currentStep >= 0,
            content: Column(
              children: [
                TextField(
                  controller: _teamANameController,
                  decoration: const InputDecoration(labelText: "Team A Name"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _teamBNameController,
                  decoration: const InputDecoration(labelText: "Team B Name"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _oversController,
                  decoration: const InputDecoration(
                    labelText: "Overs",
                    suffixText: "overs",
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          Step(
            title: const Text("Players"),
            isActive: _currentStep >= 1,
            content: SizedBox(
              height: 400,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      tabs: [
                        Tab(text: "Team A"),
                        Tab(text: "Team B"),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildPlayerList(_teamAPlayers),
                          _buildPlayerList(_teamBPlayers),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Step(
            title: const Text("Toss"),
            isActive: _currentStep >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Who won the toss?",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(
                          _teamANameController.text.isEmpty
                              ? "Team A"
                              : _teamANameController.text,
                        ),
                        value: "A",
                        groupValue: _tossWinner,
                        onChanged: (val) => setState(() => _tossWinner = val),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(
                          _teamBNameController.text.isEmpty
                              ? "Team B"
                              : _teamBNameController.text,
                        ),
                        value: "B",
                        groupValue: _tossWinner,
                        onChanged: (val) => setState(() => _tossWinner = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "Decision?",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<TossDecision>(
                        title: const Text("Bat"),
                        value: TossDecision.bat,
                        groupValue: _tossDecision,
                        onChanged: (val) =>
                            setState(() => _tossDecision = val!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<TossDecision>(
                        title: const Text("Bowl"),
                        value: TossDecision.bowl,
                        groupValue: _tossDecision,
                        onChanged: (val) =>
                            setState(() => _tossDecision = val!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerList(List<Player> players) {
    // In a real app, editable. Here, read-only list for V1
    return ListView.builder(
      itemCount: players.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(child: Text("${index + 1}")),
          title: Text(players[index].name),
        );
      },
    );
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _startMatch();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _startMatch() {
    if (_tossWinner == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select toss winner")),
      );
      return;
    }

    final matchId = DateTime.now().millisecondsSinceEpoch.toString();
    final totalOvers = int.tryParse(_oversController.text) ?? 20;

    final tossWinnerId = _tossWinner == "A" ? "team_a" : "team_b";

    final match = CricketMatch(
      id: matchId,
      teamAId: "team_a",
      teamBId: "team_b",
      teamAName: _teamANameController.text,
      teamBName: _teamBNameController.text,
      teamAPlayers: _teamAPlayers,
      teamBPlayers: _teamBPlayers,
      totalOvers: totalOvers,
      tossWinnerId: tossWinnerId,
      tossDecision: _tossDecision,
      status: MatchStatus.live,
      innings: const [], // Will be initialized by controller or service logic?
      // Ideally initialized here or in backend service.
    );

    ref.read(matchControllerProvider.notifier).loadMatch(match);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ScoringPage()),
    );
  }
}
