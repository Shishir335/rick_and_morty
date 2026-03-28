import '../../../../../core/usecases/usecase.dart';
import '../entities/character_entity.dart';
import '../repositories/i_character_repository.dart';

class GetCharactersParams {
  final int page;
  final bool isRefresh;

  GetCharactersParams({required this.page, this.isRefresh = false});
}

class GetCharactersUseCase implements UseCase<List<CharacterEntity>, GetCharactersParams> {
  final ICharacterRepository repository;

  GetCharactersUseCase(this.repository);

  @override
  Future<List<CharacterEntity>> call(GetCharactersParams params) async {
    return await repository.getCharacters(page: params.page, isRefresh: params.isRefresh);
  }
}
