import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/dio_client.dart';
import 'features/characters/data/datasources/character_local_data_source.dart';
import 'features/characters/data/datasources/character_remote_data_source.dart';
import 'features/characters/data/repositories/character_repository_impl.dart';
import 'features/characters/domain/usecases/get_characters.dart';
import 'features/characters/domain/usecases/save_edit.dart';
import 'features/characters/domain/usecases/toggle_favorite.dart';
import 'features/characters/presentation/providers/character_provider.dart';
import 'features/characters/presentation/pages/root_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Data Sources
    final dioClient = DioClient();
    final remoteDataSource = CharacterRemoteDataSourceImpl(
      dioClient: dioClient,
    );
    final localDataSource = CharacterLocalDataSourceImpl();

    // 2. Repository
    final repository = CharacterRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );

    // 3. Use Cases
    final getCharacters = GetCharactersUseCase(repository);
    final toggleFavorite = ToggleFavoriteUseCase(repository);
    final saveEdit = SaveEditUseCase(repository);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CharacterProvider(
            getCharactersUseCase: getCharacters,
            toggleFavoriteUseCase: toggleFavorite,
            saveEditUseCase: saveEdit,
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Rick and Morty Explorer',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const RootScreen(),
      ),
    );
  }
}
