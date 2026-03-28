import '../../../../../core/usecases/usecase.dart';
import '../repositories/i_character_repository.dart';

class SaveEditParams {
  final int id;
  final Map<String, dynamic> edits;

  SaveEditParams({required this.id, required this.edits});
}

class SaveEditUseCase implements UseCase<void, SaveEditParams> {
  final ICharacterRepository repository;

  SaveEditUseCase(this.repository);

  @override
  Future<void> call(SaveEditParams params) async {
    return await repository.saveEdit(params.id, params.edits);
  }
}
