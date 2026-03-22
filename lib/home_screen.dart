import 'package:flutter/material.dart';
import 'aufschreiben_screen.dart';
import 'bs_liste_screen.dart';
import 'pfand_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 250, height: 210,
              child: Image.asset(
                'assets/logobswwhite.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            const Text("BS Willingshain", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 50),
            _menueButton(context, "Aufschreiben", const AufschreibenScreen()),
            const SizedBox(height: 20),
            _menueButton(context, "Burschenschaften", const BsListeScreen()),
            const SizedBox(height: 20),
            _menueButton(context, "Pfand", const PfandScreen()),
          ],
        ),
      ),
    );
  }

  Widget _menueButton(BuildContext context, String text, Widget ziel) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: const Color.fromRGBO(233, 10, 29, 1), fixedSize: const Size(250, 60)),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ziel)),
      child: Text(text, style: const TextStyle(fontSize: 18, color: Colors.white)),
    );
  }
}