import 'package:equatable/equatable.dart';

class Player extends Equatable {
  final String id;
  final String name;
  final String? jerseyNumber; // Optional

  const Player({required this.id, required this.name, this.jerseyNumber});

  @override
  List<Object?> get props => [id, name, jerseyNumber];

  // JSON serialization will be handled in data layer if needed,
  // or we can put it here for simplicity given Clean Arch flexibility.
  // For now keeping it pure.
}
