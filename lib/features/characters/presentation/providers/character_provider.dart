import 'package:flutter/material.dart';

import '../../domain/entities/character_entity.dart';
import '../../domain/usecases/get_characters.dart';
import '../../domain/usecases/save_edit.dart';
import '../../domain/usecases/toggle_favorite.dart';

class CharacterProvider with ChangeNotifier {
  final GetCharactersUseCase getCharactersUseCase;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  final SaveEditUseCase saveEditUseCase;

  CharacterProvider({
    required this.getCharactersUseCase,
    required this.toggleFavoriteUseCase,
    required this.saveEditUseCase,
  }) {
    fetchCharacters();
  }

  final List<CharacterEntity> _characters = [];

  bool _isLoading = false;

  String _errorMessage = '';

  int _currentPage = 1;

  List<CharacterEntity> get characters => _characters;

  List<CharacterEntity> get favoriteCharacters =>
      _characters.where((c) => c.isFavorite).toList();

  bool get isLoading => _isLoading;

  String get errorMessage => _errorMessage;

  Future<void> fetchCharacters({bool isRefresh = false}) async {
    if (_isLoading) return;

    if (isRefresh) {
      _currentPage = 1;
      _characters.clear();
      _errorMessage = '';
    }

    _isLoading = true;
    notifyListeners();

    try {
      final newCharacters = await getCharactersUseCase(
        GetCharactersParams(page: _currentPage, isRefresh: isRefresh),
      );

      _characters.addAll(newCharacters);
      _currentPage++;
    } catch (e) {
      if (_characters.isEmpty) {
        _errorMessage = e.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(CharacterEntity character) async {
    final newIsFavorite = !character.isFavorite;

    // Update locally first for fast UI
    final index = _characters.indexWhere((c) => c.id == character.id);
    if (index != -1) {
      _characters[index] = _characters[index].copyWith(
        isFavorite: newIsFavorite,
      );
      notifyListeners();
    }

    // Persist
    await toggleFavoriteUseCase(
      ToggleFavoriteParams(id: character.id, isFavorite: newIsFavorite),
    );
  }

  Future<void> saveEdit(int id, Map<String, dynamic> edits) async {
    // Persist
    await saveEditUseCase(SaveEditParams(id: id, edits: edits));

    // Update locally
    final index = _characters.indexWhere((c) => c.id == id);
    if (index != -1) {
      var current = _characters[index];
      _characters[index] = current.copyWith(
        name: edits['name'] as String? ?? current.name,
        status: edits['status'] as String? ?? current.status,
        species: edits['species'] as String? ?? current.species,
        type: edits['type'] as String? ?? current.type,
        gender: edits['gender'] as String? ?? current.gender,
        originName: edits['originName'] as String? ?? current.originName,
        locationName: edits['locationName'] as String? ?? current.locationName,
      );
      notifyListeners();
    }
  }
}
