import 'package:flutter/material.dart';
import '../../domain/entities/ball.dart';

class PitchMapWidget extends StatefulWidget {
  final Function(PitchZone) onZoneSelected;
  final PitchZone? initialZone;

  const PitchMapWidget({
    super.key,
    required this.onZoneSelected,
    this.initialZone,
  });

  @override
  State<PitchMapWidget> createState() => _PitchMapWidgetState();
}

class _PitchMapWidgetState extends State<PitchMapWidget> {
  PitchZone? _selectedZone;

  @override
  void initState() {
    super.initState();
    _selectedZone = widget.initialZone;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "Select Pitch Length",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          height: 300,
          width: 120,
          decoration: BoxDecoration(
            color: Colors.brown.shade300,
            border: Border.all(color: Colors.white),
          ),
          child: Column(
            children: [
              _buildZone(
                PitchZone.yorker,
                "Yorker",
                Colors.yellow.withOpacity(0.5),
                1,
              ),
              _buildZone(
                PitchZone.full,
                "Full",
                Colors.green.withOpacity(0.5),
                2,
              ),
              _buildZone(
                PitchZone.goodLength,
                "Good",
                Colors.blue.withOpacity(0.5),
                3,
              ),
              _buildZone(
                PitchZone.short,
                "Short",
                Colors.red.withOpacity(0.5),
                2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildZone(PitchZone zone, String label, Color color, int flex) {
    final isSelected = _selectedZone == zone;
    return Expanded(
      flex: flex,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedZone = zone;
          });
          widget.onZoneSelected(zone);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 1),
          width: double.infinity,
          color: isSelected ? color.withOpacity(0.8) : color.withOpacity(0.3),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
