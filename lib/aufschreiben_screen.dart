import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'datenbank_helfer.dart';

const Color _appRed = Color.fromRGBO(233, 10, 29, 1);

class AufschreibenScreen extends StatefulWidget {
  const AufschreibenScreen({super.key});
  @override
  State<AufschreibenScreen> createState() => _AufschreibenScreenState();
}

class _AufschreibenScreenState extends State<AufschreibenScreen> {
  String? ausgewaehlteBS;
  String ausgewaehltesGetraenk = "20 L Bier";
  int anzahlGetraenk = 1;
  int anzahlGlaeserPfand = 0; 
  List<Map<String, dynamic>> alleBS = [];
  StreamSubscription? _sensorAbo;
  
  final TextEditingController _sonstigesController = TextEditingController();
  final TextEditingController _preisController = TextEditingController();

  final Map<String, double> preisListe = {
    "20 L Bier": 180.00, "30 L Bier": 270.00, "50 L Bier": 450.00,
    "Apfelweinflasche 1L": 8.50, "Flasche Cola": 8.00, "Flasche Sprite": 8.00,
    "Flasche Fanta": 8.00, "Flasche Wasser": 7.00, "Flasche O/A - Saft": 8.00,
    "Meter Bier / Apfelwein": 18.00, "Flasche Wodka": 50.00, "Flasche Bacardi": 55.00,
    "Flasche Jägermeister": 55.00, "Flasche Jack Daniel's": 65.00, "Kiste Schnaps": 40.00,
    "Sonstiges": 0.00
  };

  @override
  void initState() { 
    super.initState(); 
    _ladeBS(); 
    _starteSensor();
  }

  @override
  void dispose() {
    _sensorAbo?.cancel();
    _sonstigesController.dispose();
    _preisController.dispose();
    super.dispose();
  }

  _starteSensor() {
    _sensorAbo = accelerometerEventStream().listen((AccelerometerEvent event) {
      if (event.x.abs() > 15 || event.y.abs() > 15 || event.z.abs() > 15) {
        _resetFelder();
      }
    });
  }

  _resetFelder() {
    setState(() {
      ausgewaehltesGetraenk = "20 L Bier";
      anzahlGetraenk = 1;
      anzahlGlaeserPfand = 0;
      _sonstigesController.clear();
      _preisController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Eingaben zurückgesetzt"), duration: Duration(seconds: 1))
    );
  }

  _ladeBS() async {
    final d = await DatenbankHelfer.instanz.alleBS();
    setState(() => alleBS = d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Aufschreiben"), backgroundColor: _appRed),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Burschenschaft:", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              isExpanded: true, value: ausgewaehlteBS, hint: const Text("Bitte wählen"),
              items: alleBS.map((bs) => DropdownMenuItem(value: bs['id'].toString(), child: Text(bs['name']))).toList(),
              onChanged: (v) => setState(() => ausgewaehlteBS = v),
            ),
            const SizedBox(height: 20),
            const Text("Getränk:", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              isExpanded: true, value: ausgewaehltesGetraenk,
              items: preisListe.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => ausgewaehltesGetraenk = v!),
            ),
            if (ausgewaehltesGetraenk == "Sonstiges") ...[
              TextField(controller: _sonstigesController, decoration: const InputDecoration(labelText: "Name des Getränks")),
              TextField(controller: _preisController, decoration: const InputDecoration(labelText: "Preis in EUR"), keyboardType: TextInputType.number),
            ],
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(labelText: "Anzahl"), 
              keyboardType: TextInputType.number, 
              onChanged: (v) => anzahlGetraenk = int.tryParse(v) ?? 1
            ),
            const SizedBox(height: 30),
            const Text("Pfand (Gläser mitgegeben):", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<int>(
              isExpanded: true,
              value: anzahlGlaeserPfand,
              items: List.generate(21, (index) => index)
                  .map((i) => DropdownMenuItem(value: i, child: Text("$i Gläser (${(i * 1.80).toStringAsFixed(2)} EUR)")))
                  .toList(),
              onChanged: (v) => setState(() => anzahlGlaeserPfand = v!),
            ),
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: _speichern, 
                style: ElevatedButton.styleFrom(backgroundColor: _appRed, fixedSize: const Size(250, 60)), 
                child: const Text("Speichern", style: TextStyle(color: Colors.white, fontSize: 18))
              ),
            ),
          ],
        ),
      ),
    );
  }

  _speichern() async {
    if (ausgewaehlteBS == null) return;

    String name = ausgewaehltesGetraenk == "Sonstiges" ? _sonstigesController.text : ausgewaehltesGetraenk;
    double preis = ausgewaehltesGetraenk == "Sonstiges" ? double.tryParse(_preisController.text) ?? 0.0 : preisListe[ausgewaehltesGetraenk]!;
    
    await DatenbankHelfer.instanz.neueAufzeichnung(int.parse(ausgewaehlteBS!), name, anzahlGetraenk, preis);
    
    if (anzahlGlaeserPfand > 0) {
      await DatenbankHelfer.instanz.neueAufzeichnung(int.parse(ausgewaehlteBS!), "Pfand (Gläser ausgegeben)", anzahlGlaeserPfand, 1.80);
    }
    
    Navigator.pop(context);
  }
}