import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'dart:io' as io;
import 'package:flutter/foundation.dart'; // Buat kIsWeb
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // WAJIB ADA INI
import '../models/cart.dart';

class DBHelper {
  static Database? _db;

  Future<Database?> get db async {
    if (_db != null) return _db;
    _db = await initDatabase();
    return _db;
  }

  initDatabase() async {
    // --- FIX ERROR "databaseFactory not initialized" ---
    if (!kIsWeb &&
        (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    // ----------------------------------------------------

    io.Directory documentDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentDirectory.path, 'cart_database.db');

    var db = await openDatabase(path, version: 1, onCreate: _onCreate);
    return db;
  }

  _onCreate(Database db, int version) async {
    // Pastikan nama kolom pakai namaBarang sesuai permintaanmu
    await db.execute(
      'CREATE TABLE cart (id INTEGER PRIMARY KEY, namaBarang TEXT, harga INTEGER, deskripsi TEXT, quantity INTEGER, image TEXT)',
    );
  }

  Future<void> insert(Cart cart) async {
    var dbClient = await db;
    await dbClient!.insert(
      'cart',
      cart.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Cart>> getCartList() async {
    var dbClient = await db;
    final List<Map<String, Object?>> queryResult = await dbClient!.query(
      'cart',
    );
    return queryResult.map((e) => Cart.fromMap(e)).toList();
  }

  Future<List<Cart>> getCartListDetail(int id) async {
    var dbClient = await db;
    final List<Map<String, Object?>> queryResult = await dbClient!.query(
      'cart',
      where: 'id = ?',
      whereArgs: [id],
    );
    return queryResult.map((e) => Cart.fromMap(e)).toList();
  }

  Future<int> deleteCartItem(int id) async {
    var dbClient = await db;
    return await dbClient!.delete('cart', where: 'id = ?', whereArgs: [id]);
  }
}
