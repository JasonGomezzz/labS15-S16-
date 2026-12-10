import 'package:flutter/material.dart';

import 'screens/publicaciones_screen.dart';

void main() {
  runApp(const PublicacionesApp());
}

class PublicacionesApp extends StatelessWidget {
  const PublicacionesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Publicaciones',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const PublicacionesScreen(),
    );
  }
}
