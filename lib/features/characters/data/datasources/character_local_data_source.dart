import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

abstract class ICharacterLocalDataSource {
  Future<void> cacheCharacters(List<dynamic> charsJson, int page);
  Future<List<dynamic>> getCachedCharacters(int page);
  Future<void> clearCache();
  
  Future<void> toggleFavorite(int id, bool isFavorite);
  Future<List<int>> getFavorites();
  
  Future<void> saveEdit(int id, Map<String, dynamic> editData);
  Future<Map<int, Map<String, dynamic>>> getAllEdits();
}

class CharacterLocalDataSourceImpl implements ICharacterLocalDataSource {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('clean_rick_and_morty.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE characters (
        id INTEGER PRIMARY KEY,
        name TEXT,
        status TEXT,
        species TEXT,
        type TEXT,
        gender TEXT,
        originName TEXT,
        locationName TEXT,
        image TEXT,
        page INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY
      )
    ''');

    await db.execute('''
      CREATE TABLE edits (
        id INTEGER PRIMARY KEY,
        name TEXT,
        status TEXT,
        species TEXT,
        type TEXT,
        gender TEXT,
        originName TEXT,
        locationName TEXT
      )
    ''');
  }

  @override
  Future<void> cacheCharacters(List<dynamic> charsJson, int page) async {
    final db = await database;
    Batch batch = db.batch();

    for (var char in charsJson) {
      batch.insert('characters', {
        'id': char['id'],
        'name': char['name'],
        'status': char['status'],
        'species': char['species'],
        'type': char['type'] ?? '',
        'gender': char['gender'] ?? '',
        'originName': (char['origin'] is Map ? char['origin']['name'] : null) ?? char['originName'] ?? '',
        'locationName': (char['location'] is Map ? char['location']['name'] : null) ?? char['locationName'] ?? '',
        'image': char['image'],
        'page': page,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  @override
  Future<List<dynamic>> getCachedCharacters(int page) async {
    final db = await database;
    return await db.query(
      'characters',
      where: 'page = ?',
      whereArgs: [page],
      orderBy: 'id ASC'
    );
  }

  @override
  Future<void> clearCache() async {
    final db = await database;
    await db.delete('characters');
  }

  @override
  Future<void> toggleFavorite(int id, bool isFavorite) async {
    final db = await database;
    if (isFavorite) {
      await db.insert('favorites', {'id': id}, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
    }
  }

  @override
  Future<List<int>> getFavorites() async {
    final db = await database;
    final maps = await db.query('favorites');
    return maps.map((e) => e['id'] as int).toList();
  }

  @override
  Future<void> saveEdit(int id, Map<String, dynamic> editData) async {
    final db = await database;
    editData['id'] = id;
    await db.insert('edits', editData, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<Map<int, Map<String, dynamic>>> getAllEdits() async {
    final db = await database;
    final maps = await db.query('edits');
    
    Map<int, Map<String, dynamic>> editsMap = {};
    for (var map in maps) {
      final id = map['id'] as int;
      final copy = Map<String, dynamic>.from(map);
      copy.remove('id');
      copy.removeWhere((key, value) => value == null);
      editsMap[id] = copy;
    }
    
    return editsMap;
  }
}
