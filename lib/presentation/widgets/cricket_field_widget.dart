import 'package:flutter/material.dart';

class CricketFieldWidget extends StatefulWidget {
  final Function(double x, double y) onPositionSelected;
  final double? initialX;
  final double? initialY;

  const CricketFieldWidget({
    super.key,
    required this.onPositionSelected,
    this.initialX,
    this.initialY,
  });

  @override
  State<CricketFieldWidget> createState() => _CricketFieldWidgetState();
}

class _CricketFieldWidgetState extends State<CricketFieldWidget> {
  double? _selectedX;
  double? _selectedY;

  @override
  void initState() {
    super.initState();
    _selectedX = widget.initialX;
    _selectedY = widget.initialY;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Enforce aspect ratio or just fill?
        // Cricket fields are oval.
        return AspectRatio(
          aspectRatio: 1.0, // Circle/Oval box
          child: GestureDetector(
            onTapUp: (details) {
              final box = context.findRenderObject() as RenderBox;
              final localPos = box.globalToLocal(details.globalPosition);

              // Normalize to 0.0 - 1.0
              final width = box.size.width;
              final height = box.size.height;

              final normX = localPos.dx / width;
              final normY = localPos.dy / height;

              setState(() {
                _selectedX = normX;
                _selectedY = normY;
              });

              widget.onPositionSelected(normX, normY);
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green.shade800,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Stack(
                children: [
                  // Pitch area
                  Center(
                    child: Container(
                      width: 20,
                      height: 60,
                      color: Colors.brown.shade300,
                    ),
                  ),
                  // Inner Circle (30 yards) - rough approximation
                  Center(
                    child: Container(
                      width: constraints.maxWidth * 0.4,
                      height: constraints.maxHeight * 0.4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                    ),
                  ),
                  // Marker
                  if (_selectedX != null && _selectedY != null)
                    Positioned(
                      left:
                          _selectedX! * constraints.maxWidth -
                          10, // Center the marker
                      top: _selectedY! * constraints.maxHeight - 10,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.amber,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
