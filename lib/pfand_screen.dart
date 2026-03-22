import 'package:flutter/material.dart';
import 'datenbank_helfer.dart';

const Color _appRed = Color.fromRGBO(233, 10, 29, 1);

class PfandScreen extends StatefulWidget {
  const PfandScreen({super.key});
  @override
  State<PfandScreen> createState() => _PfandScreenState();
}

class _PfandScreenState extends State<PfandScreen> {
  String? ausgewaehlteBS;
  List<Map<String, dynamic>> alleBS = [];
  final TextEditingController _glaeserController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ladeBS();
  }

  _ladeBS() async {
    final d = await DatenbankHelfer.instanz.alleBS();
    setState(() => alleBS = d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pfand Rueckgabe"), backgroundColor: _appRed),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButton<String>(
              isExpanded: true, 
              value: ausgewaehlteBS, 
              hint: const Text("Burschenschaft wählen"),
              items: alleBS.map((bs) => DropdownMenuItem(value: bs['id'].toString(), child: Text(bs['name']))).toList(),
              onChanged: (v) => setState(() => ausgewaehlteBS = v),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _glaeserController, 
              decoration: const InputDecoration(
                labelText: "Anzahl zurückgegebene Gläser",
                helperText: "Gutschrift von 1.80 EUR pro Glas",
              ), 
              keyboardType: TextInputType.number
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _speichern, 
              style: ElevatedButton.styleFrom(backgroundColor: _appRed, minimumSize: const Size(double.infinity, 50)), 
              child: const Text("Rückgabe buchen")
            ),
          ],
        ),
      ),
    );
  }

  _speichern() async {
    if (ausgewaehlteBS == null || _glaeserController.text.isEmpty) return;
    
    int id = int.parse(ausgewaehlteBS!);
    int anzahl = int.parse(_glaeserController.text);
    
    await DatenbankHelfer.instanz.neueAufzeichnung(
      id, 
      "Rückgabe Gläser", 
      anzahl, 
      -1.80
    );
    
    Navigator.pop(context);
  }
}