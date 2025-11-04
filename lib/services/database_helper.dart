import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tarea.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'tareas.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tareas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descripcion TEXT,
        prioridad TEXT NOT NULL,
        fecha_vencimiento TEXT NOT NULL,
        completada INTEGER DEFAULT 0
      )
    ''');
  }

  // Insertar tarea (create)
  Future<int> insertTarea(Tarea tarea) async {
    Database db = await database;
    return await db.insert('tareas', tarea.toMap());
  }

  //Obtener tareas
  Future<List<Tarea>> getTareas() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('tareas');
    return List.generate(maps.length, (i) {
      return Tarea.fromMap(maps[i]);
    });
  }

  //Actualizar tarea (update)
  Future<int> updateTarea(Tarea tarea) async {
    Database db = await database;
    return await db.update(
      'tareas',
      tarea.toMap(),
      where: 'id = ?',
      whereArgs: [tarea.id],
    );
  }

  //Eliminar tarea (delete)
  Future<int> deleteTarea(int id) async {
    Database db = await database;
    return await db.delete(
      'tareas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}