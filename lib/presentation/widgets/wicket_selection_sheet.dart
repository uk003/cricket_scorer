import 'package:flutter/material.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/ball.dart';
import '../../domain/entities/commands/wicket_command.dart';

class WicketSelectionWidget extends StatefulWidget {
  final CricketMatch match;
  final String currentStrikerId;
  final String currentNonStrikerId;
  final double? fieldX;
  final double? fieldY;
  final PitchZone? pitchZone;
  final Function(WicketCommand) onConfirmed;

  const WicketSelectionWidget({
    super.key,
    required this.match,
    required this.currentStrikerId,
    required this.currentNonStrikerId,
    this.fieldX,
    this.fieldY,
    this.pitchZone,
    required this.onConfirmed,
  });

  @override
  State<WicketSelectionWidget> createState() => _WicketSelectionWidgetState();
}

class _WicketSelectionWidgetState extends State<WicketSelectionWidget> {
  WicketType _selectedType = WicketType.caught;
  String? _selectedFielderId;
  late String _writerId; // Who is out (Striker default)
  String? _nextBatsmanId;
  bool _didCross = false;
  int _completedRuns = 0;

  @override
  void initState() {
    super.initState();
    _writerId = widget.currentStrikerId;
  }

  @override
  Widget build(BuildContext context) {
    // Determine batting/bowling teams
    // MatchModel doesn't easily say "Team A is batting". We need to check innings.
    // Assuming we use match.teamAPlayers and match.teamBPlayers.
    // We can infer strictly from strikerId membership, or just pass lists.
    // Optimistic: match.teamAPlayers contains striker.

    final battingTeamPlayers =
        widget.match.teamAPlayers.any((p) => p.id == widget.currentStrikerId)
        ? widget.match.teamAPlayers
        : widget.match.teamBPlayers;

    final bowlingTeamPlayers = battingTeamPlayers == widget.match.teamAPlayers
        ? widget.match.teamBPlayers
        : widget.match.teamAPlayers;

    // Filter available next batsmen (not out, and not current pair)
    // We don't have "isOut" flag in PlayerModel easily here without checking innings events.
    // For V1, just show all players except current pair.
    final availableBatsmen = battingTeamPlayers
        .where(
          (p) =>
              p.id != widget.currentStrikerId &&
              p.id != widget.currentNonStrikerId,
        )
        .toList();

    return Container(
      padding: const EdgeInsets.all(16),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text("Wicket Details", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),

          // 1. Wicket Type
          DropdownButton<WicketType>(
            value: _selectedType,
            items: WicketType.values.where((t) => t != WicketType.none).map((
              t,
            ) {
              return DropdownMenuItem(
                value: t,
                child: Text(t.toString().split('.').last.toUpperCase()),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedType = v!),
          ),

          // 2. Who is Out? (Only for RunOut/Obstructing usually, but good to have flexibility)
          if (_selectedType == WicketType.runOut ||
              _selectedType == WicketType.obstructingField) ...[
            const SizedBox(height: 16),
            const Text("Who is Out?"),
            Row(
              children: [
                Radio<String>(
                  value: widget.currentStrikerId,
                  groupValue: _writerId,
                  onChanged: (v) => setState(() => _writerId = v!),
                ),
                const Text("Striker"),
                Radio<String>(
                  value: widget.currentNonStrikerId,
                  groupValue: _writerId,
                  onChanged: (v) => setState(() => _writerId = v!),
                ),
                const Text("Non-Striker"),
              ],
            ),
          ],

          // 3. Fielder (Conditional)
          if (_requiresFielder(_selectedType)) ...[
            const SizedBox(height: 16),
            const Text("Fielder involved"),
            DropdownButton<String>(
              value: _selectedFielderId,
              hint: const Text("Select Fielder"),
              isExpanded: true,
              items: bowlingTeamPlayers.map((p) {
                return DropdownMenuItem(value: p.id, child: Text(p.name));
              }).toList(),
              onChanged: (v) => setState(() => _selectedFielderId = v),
            ),
          ],

          // 4. Run Out Details
          if (_selectedType == WicketType.runOut) ...[
            CheckboxListTile(
              title: const Text("Did they cross?"),
              value: _didCross,
              onChanged: (v) => setState(() => _didCross = v!),
            ),
            TextFormField(
              initialValue: '0',
              decoration: const InputDecoration(labelText: "Completed Runs"),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  setState(() => _completedRuns = int.tryParse(v) ?? 0),
            ),
          ],

          // 5. Next Batsman
          const SizedBox(height: 16),
          const Text("Next Batsman"),
          DropdownButton<String>(
            value: _nextBatsmanId,
            hint: const Text("Select Incoming Batsman"),
            isExpanded: true,
            items: availableBatsmen.map((p) {
              return DropdownMenuItem(value: p.id, child: Text(p.name));
            }).toList(),
            onChanged: (v) => setState(() => _nextBatsmanId = v),
          ),

          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _nextBatsmanId == null
                ? null
                : () {
                    final command = WicketCommand(
                      wicketType: _selectedType,
                      batsmanId: _writerId,
                      fielderId: _selectedFielderId,
                      didCross: _didCross,
                      completedRuns: _completedRuns,
                      nextBatsmanId: _nextBatsmanId,
                      fieldX: widget.fieldX,
                      fieldY: widget.fieldY,
                      pitchZone: widget.pitchZone ?? PitchZone.none,
                    );
                    widget.onConfirmed(command);
                    Navigator.pop(context);
                  },
            child: const Text("Confirm Wicket"),
          ),
        ],
      ),
    );
  }

  bool _requiresFielder(WicketType type) {
    return type == WicketType.caught ||
        type == WicketType.runOut ||
        type == WicketType.stumped ||
        type == WicketType.caughtAndBowled;
  }
}
