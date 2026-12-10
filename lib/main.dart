import 'package:flutter/material.dart';

import 'screens/publicaciones_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PublicacionesApp());
}

class PublicacionesApp extends StatelessWidget {
  const PublicacionesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Publicaciones',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const PublicacionesScreen(),
    );
  }
}
