import 'package:sqflite/sqflite.dart';

/// Akses SQLite. Data tetap ada setelah aplikasi ditutup.
class DatabaseService {
  static const tOwners = 'owners';
  static const tPets = 'pets';
  static const tCages = 'cages';
  static const tBookings = 'bookings';
  static const tLogs = 'daily_logs';

  Future<Database>? _opening;

  Future<Database> get _database => _opening ??= _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      '$dir/pet_hotel.db',
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        // v2: tarif dikunci, check-out aktual, foto catatan harian.
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE $tBookings ADD COLUMN nightly_rate INTEGER');
          await db.execute(
              'ALTER TABLE $tBookings ADD COLUMN actual_check_out TEXT');
          await db.execute('ALTER TABLE $tLogs ADD COLUMN photo_path TEXT');
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tOwners (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            address TEXT NOT NULL DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE $tPets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            owner_id INTEGER NOT NULL REFERENCES $tOwners(id),
            name TEXT NOT NULL,
            species TEXT NOT NULL,
            weight_kg REAL NOT NULL,
            vaccinated INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE $tCages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE $tBookings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            pet_id INTEGER NOT NULL REFERENCES $tPets(id),
            cage_id INTEGER NOT NULL REFERENCES $tCages(id),
            check_in TEXT NOT NULL,
            check_out TEXT NOT NULL,
            bath_count INTEGER NOT NULL DEFAULT 0,
            status TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            nightly_rate INTEGER,
            actual_check_out TEXT
          )''');
        await db.execute('''
          CREATE TABLE $tLogs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            booking_id INTEGER NOT NULL REFERENCES $tBookings(id),
            date TEXT NOT NULL,
            meal TEXT NOT NULL,
            condition TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            photo_path TEXT
          )''');

        // Data awal agar aplikasi langsung bisa dicoba.
        for (var i = 1; i <= 4; i++) {
          await db.insert(tCages, {
            'name': 'Kandang $i',
            'description': i <= 2
                ? 'Ukuran kecil (kucing / anjing kecil)'
                : 'Ukuran besar (anjing besar)',
          });
        }
      },
    );
  }

  Future<List<Map<String, Object?>>> queryAll(String table,
      {String? orderBy}) async {
    final db = await _database;
    return db.query(table, orderBy: orderBy);
  }

  Future<int> insert(String table, Map<String, Object?> values) async {
    final db = await _database;
    return db.insert(table, values);
  }

  Future<int> update(String table, Map<String, Object?> values, int id) async {
    final db = await _database;
    return db.update(table, values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, int id) async {
    final db = await _database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteWhere(
      String table, String where, List<Object?> whereArgs) async {
    final db = await _database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }
}
