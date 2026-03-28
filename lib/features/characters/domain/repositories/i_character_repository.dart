// lib/features/characters/domain/repositories/i_character_repository.dart
import '../entities/character_entity.dart';

abstract class ICharacterRepository {
  Future<List<CharacterEntity>> getCharacters({required int page, required bool isRefresh});
  Future<void> saveEdit(int id, Map<String, dynamic> edits);
  Future<void> toggleFavorite(int id, bool isFavorite);
}
