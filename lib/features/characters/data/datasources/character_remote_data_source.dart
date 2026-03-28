import '../../../../core/network/dio_client.dart';

abstract class ICharacterRemoteDataSource {
  Future<List<dynamic>> fetchCharacters(int page);
}

class CharacterRemoteDataSourceImpl implements ICharacterRemoteDataSource {
  final DioClient dioClient;

  CharacterRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<List<dynamic>> fetchCharacters(int page) async {
    final response = await dioClient.get('/character', queryParameters: {'page': page});

    if (response.statusCode == 200) {
      return response.data['results'];
    } else {
      throw Exception('Failed to load characters from API');
    }
  }
}

