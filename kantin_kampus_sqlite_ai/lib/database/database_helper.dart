import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/produk.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'kantin_kampus.db';
  static const int _databaseVersion = 1;
  static const String tableProduk = 'produk';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableProduk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        deskripsi TEXT NOT NULL DEFAULT ''
      )
    ''');

    final batch = db.batch();
    batch.insert(tableProduk, {
      'nama': 'Nasi Goreng',
      'harga': 15000,
      'deskripsi': 'Nasi goreng spesial kantin kampus.',
    });
    batch.insert(tableProduk, {
      'nama': 'Mie Ayam',
      'harga': 12000,
      'deskripsi': 'Mie ayam dengan topping ayam.',
    });
    batch.insert(tableProduk, {
      'nama': 'Ayam Geprek',
      'harga': 18000,
      'deskripsi': 'Ayam geprek dengan sambal.',
    });
    batch.insert(tableProduk, {
      'nama': 'Es Teh',
      'harga': 5000,
      'deskripsi': 'Es teh manis segar.',
    });
    await batch.commit(noResult: true);
  }

  Future<List<Produk>> getAllProduk() async {
    final db = await database;
    final result = await db.query(
      tableProduk,
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return result.map(Produk.fromMap).toList();
  }

  Future<int> insertProduk(Produk produk) async {
    final db = await database;
    return db.insert(tableProduk, produk.toMap());
  }

  Future<int> updateProduk(Produk produk) async {
    if (produk.id == null) {
      throw ArgumentError('ID produk wajib diisi untuk update.');
    }
    final db = await database;
    return db.update(
      tableProduk,
      produk.toMap(),
      where: 'id = ?',
      whereArgs: [produk.id],
    );
  }

  Future<int> deleteProduk(int id) async {
    final db = await database;
    return db.delete(
      tableProduk,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
