import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/entities/character_entity.dart';
import '../../domain/repositories/i_character_repository.dart';
import '../datasources/character_local_data_source.dart';
import '../datasources/character_remote_data_source.dart';
import '../models/character_model.dart';

class CharacterRepositoryImpl implements ICharacterRepository {
  final ICharacterRemoteDataSource remoteDataSource;
  final ICharacterLocalDataSource localDataSource;

  CharacterRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<CharacterEntity>> getCharacters({required int page, required bool isRefresh}) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    bool isOnline = !connectivityResult.contains(ConnectivityResult.none);

    List<dynamic> resultsList;

    if (isOnline) {
      try {
        if (isRefresh && page == 1) {
          await localDataSource.clearCache();
        }
        resultsList = await remoteDataSource.fetchCharacters(page);
        await localDataSource.cacheCharacters(resultsList, page);
      } catch (e) {
        resultsList = await localDataSource.getCachedCharacters(page);
      }
    } else {
      resultsList = await localDataSource.getCachedCharacters(page);
    }

    final editsByCharId = await localDataSource.getAllEdits();
    final favorites = await localDataSource.getFavorites();

    return resultsList.map((json) {
      CharacterModel model = CharacterModel.fromJson(json as Map<String, dynamic>);
      
      model = model.mergeWithEdits(editsByCharId[model.id]);
      
      if (favorites.contains(model.id)) {
        model = model.copyWithModel(isFavorite: true);
      }
      
      return model;
    }).toList();
  }

  @override
  Future<void> saveEdit(int id, Map<String, dynamic> edits) async {
    await localDataSource.saveEdit(id, edits);
  }

  @override
  Future<void> toggleFavorite(int id, bool isFavorite) async {
    await localDataSource.toggleFavorite(id, isFavorite);
  }
}
