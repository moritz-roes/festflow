import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatenbankHelfer {
  static final DatenbankHelfer instanz = DatenbankHelfer._init();
  static Database? _datenbank;

  DatenbankHelfer._init();

  Future<Database> get datenbank async {
    if (_datenbank != null) return _datenbank!;
    _datenbank = await _initDB('bs_willingshain.db');
    return _datenbank!;
  }

  Future<Database> _initDB(String dateiPfad) async {
    final dbPfad = await getDatabasesPath();
    final pfad = join(dbPfad, dateiPfad);
    return await openDatabase(pfad, version: 1, onCreate: _erstelleDB);
  }

  Future _erstelleDB(Database db, int version) async {
    await db.execute('CREATE TABLE burschenschaften (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)');
    await db.execute('''
      CREATE TABLE aufzeichnungen (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bs_id INTEGER,
        getraenk TEXT,
        anzahl INTEGER,
        einzelpreis REAL,
        zeitpunkt TEXT
      )
    ''');
  }

  Future<int> neueBS(String name) async {
    final db = await instanz.datenbank;
    return await db.insert('burschenschaften', {'name': name});
  }

  Future<List<Map<String, dynamic>>> alleBS() async {
    final db = await instanz.datenbank;
    return await db.query('burschenschaften');
  }

  Future neueAufzeichnung(int bsId, String getraenk, int anzahl, double preis) async {
    final db = await instanz.datenbank;
    await db.insert('aufzeichnungen', {
      'bs_id': bsId,
      'getraenk': getraenk,
      'anzahl': anzahl,
      'einzelpreis': preis,
      'zeitpunkt': DateTime.now().toString()
    });
  }

  Future loescheAlleAufzeichnungen() async {
    final db = await instanz.datenbank;
    await db.delete('aufzeichnungen');
  }

  Future<List<Map<String, dynamic>>> holeAlleDaten() async {
    final db = await instanz.datenbank;
    return await db.rawQuery('''
      SELECT b.name, a.getraenk, a.anzahl, a.einzelpreis, (a.anzahl * a.einzelpreis) AS gesamt, a.zeitpunkt 
      FROM aufzeichnungen a 
      JOIN burschenschaften b ON a.bs_id = b.id
    ''');
  }
}