import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/player.dart';

part 'player_model.g.dart';

@JsonSerializable()
class PlayerModel extends Player {
  const PlayerModel({
    required super.id,
    required super.name,
    super.jerseyNumber,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerModelFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerModelToJson(this);

  factory PlayerModel.fromEntity(Player player) {
    return PlayerModel(
      id: player.id,
      name: player.name,
      jerseyNumber: player.jerseyNumber,
    );
  }
}
