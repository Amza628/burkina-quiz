import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  DatabaseHelper._();

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'burkina_quiz.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table profil
    await db.execute('''
      CREATE TABLE profil (
        id INTEGER PRIMARY KEY,
        pseudo TEXT NOT NULL,
        avatar TEXT NOT NULL,
        langue TEXT NOT NULL DEFAULT 'fr',
        total_parties INTEGER NOT NULL DEFAULT 0,
        total_correct INTEGER NOT NULL DEFAULT 0,
        date_inscription TEXT NOT NULL,
        theme TEXT NOT NULL DEFAULT 'dark'
      )
    ''');

    // Table historique des parties
    await db.execute('''
      CREATE TABLE historique (
        id TEXT PRIMARY KEY,
        module TEXT NOT NULL,
        categorie TEXT NOT NULL,
        difficulte TEXT NOT NULL,
        score INTEGER NOT NULL,
        total INTEGER NOT NULL,
        date TEXT NOT NULL,
        reponses TEXT NOT NULL
      )
    ''');

    // Table progression modules
    await db.execute('''
      CREATE TABLE progression_modules (
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        debloque INTEGER NOT NULL DEFAULT 0,
        meilleur_score INTEGER NOT NULL DEFAULT 0,
        parties_jouees INTEGER NOT NULL DEFAULT 0,
        complete INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Table badges
    await db.execute('''
      CREATE TABLE badges (
        id TEXT PRIMARY KEY,
        obtenu INTEGER NOT NULL DEFAULT 0,
        date_obtention TEXT
      )
    ''');

    // Table settings (xp, theme, langue, etc.)
    await db.execute('''
      CREATE TABLE settings (
        cle TEXT PRIMARY KEY,
        valeur TEXT NOT NULL
      )
    ''');
  }

  // ── Settings ──────────────────────────────────────────────────────────────
  Future<String?> getSetting(String cle) async {
    final d = await db;
    final rows = await d.query('settings', where: 'cle = ?', whereArgs: [cle]);
    if (rows.isEmpty) return null;
    return rows.first['valeur'] as String;
  }

  Future<void> setSetting(String cle, String valeur) async {
    final d = await db;
    await d.insert(
      'settings',
      {'cle': cle, 'valeur': valeur},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ── Profil ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> getProfil() async {
    final d = await db;
    final rows = await d.query('profil', limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> saveProfil(Map<String, dynamic> data) async {
    final d = await db;
    await d.insert('profil', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateProfil(Map<String, dynamic> data) async {
    final d = await db;
    await d.update('profil', data, where: 'id = ?', whereArgs: [1]);
  }

  // ── Historique ────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getHistorique() async {
    final d = await db;
    return d.query('historique', orderBy: 'date DESC');
  }

  Future<void> insertPartie(Map<String, dynamic> data) async {
    final d = await db;
    await d.insert('historique', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> clearHistorique() async {
    final d = await db;
    await d.delete('historique');
  }

  // ── Progression modules ───────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getModules() async {
    final d = await db;
    return d.query('progression_modules');
  }

  Future<void> upsertModule(Map<String, dynamic> data) async {
    final d = await db;
    await d.insert('progression_modules', data,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> initModulesSiVide(List<Map<String, dynamic>> modules) async {
    final d = await db;
    final existing = await d.query('progression_modules');
    if (existing.isEmpty) {
      for (final m in modules) {
        await d.insert('progression_modules', m);
      }
    }
  }

  // ── Badges ────────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getBadges() async {
    final d = await db;
    return d.query('badges');
  }

  Future<void> upsertBadge(Map<String, dynamic> data) async {
    final d = await db;
    await d.insert('badges', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> initBadgesSiVide(List<String> ids) async {
    final d = await db;
    final existing = await d.query('badges');
    if (existing.isEmpty) {
      for (final id in ids) {
        await d.insert('badges', {'id': id, 'obtenu': 0, 'date_obtention': null});
      }
    }
  }

  // ── Reset complet ─────────────────────────────────────────────────────────
  Future<void> resetTout() async {
    final d = await db;
    await d.delete('historique');
    await d.delete('progression_modules');
    await d.delete('badges');
    await d.delete('settings');
    await d.delete('profil');
  }
}
