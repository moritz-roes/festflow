import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';
import 'dart:io';
import 'datenbank_helfer.dart';

const Color _appRed = Color.fromRGBO(233, 10, 29, 1);

class BsListeScreen extends StatefulWidget {
  const BsListeScreen({super.key});
  @override
  State<BsListeScreen> createState() => _BsListeScreenState();
}

class _BsListeScreenState extends State<BsListeScreen> {
  final TextEditingController _bsController = TextEditingController();
  List<Map<String, dynamic>> alleBS = [];
  StreamSubscription? _sensorAbo;

  @override
  void initState() {
    super.initState();
    _ladeBS();
    _starteSensor();
  }

  @override
  void dispose() {
    _sensorAbo?.cancel();
    _bsController.dispose();
    super.dispose();
  }

  _starteSensor() {
    _sensorAbo = accelerometerEventStream().listen((AccelerometerEvent event) {
      if (event.x.abs() > 20 || event.y.abs() > 20 || event.z.abs() > 20) {
        _export();
      }
    });
  }

  _ladeBS() async {
    final db = await DatenbankHelfer.instanz.datenbank;
    final d = await db.rawQuery('''
      SELECT b.id, b.name, 
      (SELECT SUM(a.anzahl * a.einzelpreis) FROM aufzeichnungen a WHERE a.bs_id = b.id) as summe
      FROM burschenschaften b
    ''');
    setState(() => alleBS = d);
  }

  Future<List<Map<String, dynamic>>> _holeDetails(int bsId) async {
    final db = await DatenbankHelfer.instanz.datenbank;
    return await db.query('aufzeichnungen', where: 'bs_id = ?', whereArgs: [bsId]);
  }

  _export() async {
    final daten = await DatenbankHelfer.instanz.holeAlleDaten();
    if (daten.isEmpty) return;

    List<List<dynamic>> csvData = [
      ["Burschenschaft", "Getränk", "Anzahl", "Einzelpreis EUR", "Gesamt EUR", "Datum"]
    ];

    for (var r in daten) {
      csvData.add([
        r['name'], r['getraenk'], r['anzahl'], 
        r['einzelpreis'].toStringAsFixed(2), 
        r['gesamt'].toStringAsFixed(2), r['zeitpunkt']
      ]);
    }

    final pfad = await getTemporaryDirectory();
    final datei = File('${pfad.path}/Export_Willingshain.csv');
    await datei.writeAsString(const ListToCsvConverter().convert(csvData));

    if (!mounted) return;

    final box = context.findRenderObject() as RenderBox?;
    final rect = box == null
      ? const Rect.fromLTWH(0, 0, 1, 1)
      : box.localToGlobal(Offset.zero) & box.size;

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(datei.path)],
        sharePositionOrigin: rect,
      ),
    );

    if (!mounted) return;
    _zeigeLoeschDialog();
  }

  void _zeigeLoeschDialog() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Export erfolgreich?"),
        content: const Text("Sollen alle Einträge jetzt gelöscht werden?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Nein")),
          TextButton(
            onPressed: () async {
              await DatenbankHelfer.instanz.loescheAlleAufzeichnungen();
              Navigator.pop(c);
              _ladeBS();
            },
            child: const Text("Ja, alles leeren", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Burschenschaften"), backgroundColor: _appRed),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _bsController, decoration: const InputDecoration(hintText: "Neue Burschenschaft"))),
                IconButton(
                  icon: const Icon(Icons.add, color: _appRed),
                  onPressed: () async {
                    if (_bsController.text.isNotEmpty) {
                      await DatenbankHelfer.instanz.neueBS(_bsController.text);
                      _bsController.clear();
                      _ladeBS();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: alleBS.length,
              itemBuilder: (c, i) {
                double total = alleBS[i]['summe'] ?? 0.0;
                int bsId = alleBS[i]['id'];

                return Card(
                  color: Colors.grey[900],
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ExpansionTile(
                    iconColor: _appRed,
                    collapsedIconColor: Colors.white,
                    title: Text(alleBS[i]['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: _appRed)),
                    subtitle: Text("Summe: ${total.toStringAsFixed(2)} EUR", style: const TextStyle(color: Colors.green)),
                    children: [
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: _holeDetails(bsId),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Padding(padding: EdgeInsets.all(10), child: Text("Keine Einträge"));
                          return Column(
                            children: snapshot.data!.map((eintrag) {
                              return ListTile(
                                title: Text("${eintrag['anzahl']}x ${eintrag['getraenk']}", style: const TextStyle(fontSize: 13)),
                                trailing: Text("${(eintrag['anzahl'] * eintrag['einzelpreis']).toStringAsFixed(2)} €"),
                              );
                            }).toList(),
                          );
                        },
                      )
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _appRed, minimumSize: const Size(double.infinity, 50)),
              onPressed: _export,
              child: const Text("Abrechnen & Export (Schütteln)", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}