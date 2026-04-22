import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

void main() {
  runApp(const PizzaOrderApp());
}

class PizzaOrderApp extends StatelessWidget {
  const PizzaOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pizzeria Roma',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD62828),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.playfairDisplayTextTheme(),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}