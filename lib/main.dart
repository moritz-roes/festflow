import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

const Color _appRed = Color.fromRGBO(233, 10, 29, 1);

void main() {
  runApp(const MeinApp());
}

class MeinApp extends StatelessWidget {
  const MeinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fest Flow BSW',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(seedColor: _appRed, brightness: Brightness.dark),
        primaryColor: _appRed,
        textTheme: GoogleFonts.robotoTextTheme(ThemeData.dark().textTheme),
      ),
      home: const HomePage(),
    );
  }
}