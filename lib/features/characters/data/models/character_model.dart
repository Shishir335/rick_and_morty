import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/character_entity.dart';

part 'character_model.g.dart';

@JsonSerializable()
class CharacterModel extends CharacterEntity {
  const CharacterModel({
    required super.id,
    required super.name,
    required super.status,
    required super.species,
    @JsonKey(defaultValue: '') required super.type,
    @JsonKey(defaultValue: '') required super.gender,
    @JsonKey(readValue: _readOriginName, defaultValue: '') required super.originName,
    @JsonKey(readValue: _readLocationName, defaultValue: '') required super.locationName,
    required super.image,
    super.isFavorite,
  });

  static Object? _readOriginName(Map json, String key) {
    return json['originName'] ?? (json['origin'] is Map ? json['origin']['name'] : null);
  }

  static Object? _readLocationName(Map json, String key) {
    return json['locationName'] ?? (json['location'] is Map ? json['location']['name'] : null);
  }

  factory CharacterModel.fromJson(Map<String, dynamic> json) => _$CharacterModelFromJson(json);

  factory CharacterModel.fromEntity(CharacterEntity entity) {
    return CharacterModel(
      id: entity.id,
      name: entity.name,
      status: entity.status,
      species: entity.species,
      type: entity.type,
      gender: entity.gender,
      originName: entity.originName,
      locationName: entity.locationName,
      image: entity.image,
      isFavorite: entity.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => _$CharacterModelToJson(this);

  CharacterModel mergeWithEdits(Map<String, dynamic>? edits) {
    if (edits == null || edits.isEmpty) return this;
    
    return CharacterModel(
      id: id,
      name: edits['name'] as String? ?? name,
      status: edits['status'] as String? ?? status,
      species: edits['species'] as String? ?? species,
      type: edits['type'] as String? ?? type,
      gender: edits['gender'] as String? ?? gender,
      originName: edits['originName'] as String? ?? originName,
      locationName: edits['locationName'] as String? ?? locationName,
      image: image,
      isFavorite: isFavorite,
    );
  }

  CharacterModel copyWithModel({
    bool? isFavorite,
  }) {
    return CharacterModel(
      id: id,
      name: name,
      status: status,
      species: species,
      type: type,
      gender: gender,
      originName: originName,
      locationName: locationName,
      image: image,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
