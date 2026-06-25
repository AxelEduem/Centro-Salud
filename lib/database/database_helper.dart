import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/atencion.dart';
import '../models/cita.dart';
import '../models/especialidad.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'centro_salud.db';
  static const _databaseVersion = 1;

  static const tableEspecialidades = 'especialidades';
  static const tableCitas = 'citas';
  static const tableAtenciones = 'atenciones';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final fullPath = path.join(databasePath, _databaseName);

    return openDatabase(
      fullPath,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await _insertInitialEspecialidades(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE $tableEspecialidades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL UNIQUE,
        citasDisponibles INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCitas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombrePaciente TEXT NOT NULL,
        especialidadId INTEGER NOT NULL,
        hora TEXT NOT NULL,
        estado TEXT NOT NULL CHECK (estado IN ('Registrada', 'Atendida', 'Anulada')),
        FOREIGN KEY (especialidadId) REFERENCES $tableEspecialidades (id)
          ON UPDATE CASCADE
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableAtenciones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        citaId INTEGER NOT NULL UNIQUE,
        nombreDoctor TEXT NOT NULL,
        sintomas TEXT NOT NULL,
        diagnostico TEXT NOT NULL,
        FOREIGN KEY (citaId) REFERENCES $tableCitas (id)
          ON UPDATE CASCADE
          ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _insertInitialEspecialidades(Database db) async {
    const especialidades = [
      'Medicina General',
      'Pediatría',
      'Cardiología',
      'Ginecología',
      'Odontología',
    ];

    final batch = db.batch();
    for (final nombre in especialidades) {
      batch.insert(tableEspecialidades, {
        'nombre': nombre,
        'citasDisponibles': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  Future<int> insertEspecialidad(Especialidad especialidad) async {
    final db = await database;
    return db.insert(
      tableEspecialidades,
      especialidad.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Especialidad>> getEspecialidades() async {
    final db = await database;
    final rows = await db.query(tableEspecialidades, orderBy: 'id ASC');
    return rows.map(Especialidad.fromMap).toList();
  }

  Future<Especialidad?> getEspecialidadById(int id) async {
    final db = await database;
    final rows = await db.query(
      tableEspecialidades,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    return Especialidad.fromMap(rows.first);
  }

  Future<int> updateEspecialidad(Especialidad especialidad) async {
    final id = especialidad.id;
    if (id == null) {
      throw ArgumentError('La especialidad debe tener id para actualizarse.');
    }

    final db = await database;
    return db.update(
      tableEspecialidades,
      especialidad.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateDisponibilidad(int especialidadId, int cantidad) async {
    final db = await database;
    return db.update(
      tableEspecialidades,
      {'citasDisponibles': cantidad},
      where: 'id = ?',
      whereArgs: [especialidadId],
    );
  }

  Future<int> deleteEspecialidad(int id) async {
    final db = await database;
    return db.delete(tableEspecialidades, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertCita(Cita cita) async {
    final db = await database;
    return db.insert(tableCitas, cita.toMap());
  }

  Future<bool> registrarCita(Cita cita) async {
    final db = await database;

    return db.transaction((txn) async {
      final rows = await txn.query(
        tableEspecialidades,
        columns: ['citasDisponibles'],
        where: 'id = ?',
        whereArgs: [cita.especialidadId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw ArgumentError('La especialidad seleccionada no existe.');
      }

      final disponibles = rows.first['citasDisponibles'] as int;
      if (disponibles <= 0) {
        return false;
      }

      await txn.insert(tableCitas, cita.toMap());
      await txn.update(
        tableEspecialidades,
        {'citasDisponibles': disponibles - 1},
        where: 'id = ?',
        whereArgs: [cita.especialidadId],
      );
      return true;
    });
  }

  Future<List<Cita>> getCitas() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.*, e.nombre AS especialidadNombre
      FROM $tableCitas c
      INNER JOIN $tableEspecialidades e ON e.id = c.especialidadId
      ORDER BY c.hora ASC, c.nombrePaciente ASC
    ''');
    return rows.map(Cita.fromMap).toList();
  }

  Future<List<Cita>> getCitasByEstado(String estado) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT c.*, e.nombre AS especialidadNombre
      FROM $tableCitas c
      INNER JOIN $tableEspecialidades e ON e.id = c.especialidadId
      WHERE c.estado = ?
      ORDER BY c.hora ASC, c.nombrePaciente ASC
      ''',
      [estado],
    );
    return rows.map(Cita.fromMap).toList();
  }

  Future<List<Cita>> getCitasByEspecialidad(int especialidadId) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT c.*, e.nombre AS especialidadNombre
      FROM $tableCitas c
      INNER JOIN $tableEspecialidades e ON e.id = c.especialidadId
      WHERE c.especialidadId = ?
      ORDER BY c.hora ASC, c.nombrePaciente ASC
      ''',
      [especialidadId],
    );
    return rows.map(Cita.fromMap).toList();
  }

  Future<int> updateCita(Cita cita) async {
    final id = cita.id;
    if (id == null) {
      throw ArgumentError('La cita debe tener id para actualizarse.');
    }

    final db = await database;
    return db.update(
      tableCitas,
      cita.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateCitaEstado(int citaId, String estado) async {
    if (!CitaEstado.valores.contains(estado)) {
      throw ArgumentError('Estado de cita no válido: $estado');
    }

    final db = await database;
    return db.update(
      tableCitas,
      {'estado': estado},
      where: 'id = ?',
      whereArgs: [citaId],
    );
  }

  Future<void> cancelarCita(int citaId) async {
  final db = await database;

  await db.update(
    tableCitas,
    {'estado': CitaEstado.anulada},
    where: 'id = ?',
    whereArgs: [citaId],
  );
}

  Future<int> deleteCita(int id) async {
    final db = await database;
    return db.delete(tableCitas, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertAtencion(Atencion atencion) async {
    final db = await database;
    return db.insert(tableAtenciones, atencion.toMap());
  }

  Future<void> registrarAtencion(Atencion atencion) async {
    final db = await database;

    await db.transaction((txn) async {
      final citaRows = await txn.query(
        tableCitas,
        columns: ['estado'],
        where: 'id = ?',
        whereArgs: [atencion.citaId],
        limit: 1,
      );

      if (citaRows.isEmpty) {
        throw ArgumentError('La cita seleccionada no existe.');
      }

      final estado = citaRows.first['estado'] as String;
      if (estado != CitaEstado.registrada) {
        throw StateError('Solo se pueden atender citas registradas.');
      }

      await txn.insert(tableAtenciones, atencion.toMap());
      await txn.update(
        tableCitas,
        {'estado': CitaEstado.atendida},
        where: 'id = ?',
        whereArgs: [atencion.citaId],
      );
    });
  }

  Future<List<Atencion>> getAtenciones() async {
    final db = await database;
    final rows = await db.query(tableAtenciones, orderBy: 'id DESC');
    return rows.map(Atencion.fromMap).toList();
  }

  Future<Atencion?> getAtencionByCita(int citaId) async {
    final db = await database;
    final rows = await db.query(
      tableAtenciones,
      where: 'citaId = ?',
      whereArgs: [citaId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    return Atencion.fromMap(rows.first);
  }

  Future<int> updateAtencion(Atencion atencion) async {
    final id = atencion.id;
    if (id == null) {
      throw ArgumentError('La atención debe tener id para actualizarse.');
    }

    final db = await database;
    return db.update(
      tableAtenciones,
      atencion.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAtencion(int id) async {
    final db = await database;
    return db.delete(tableAtenciones, where: 'id = ?', whereArgs: [id]);
  }
}
