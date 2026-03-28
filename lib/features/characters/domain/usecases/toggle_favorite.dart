import '../../../../../core/usecases/usecase.dart';
import '../repositories/i_character_repository.dart';

class ToggleFavoriteParams {
  final int id;
  final bool isFavorite;

  ToggleFavoriteParams({required this.id, required this.isFavorite});
}

class ToggleFavoriteUseCase implements UseCase<void, ToggleFavoriteParams> {
  final ICharacterRepository repository;

  ToggleFavoriteUseCase(this.repository);

  @override
  Future<void> call(ToggleFavoriteParams params) async {
    return await repository.toggleFavorite(params.id, params.isFavorite);
  }
}
