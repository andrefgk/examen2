// lib/main.dart

import 'package:flutter/material.dart'; // Importa el paquete principal de Flutter con widgets Material Design
import 'screens/home_screen.dart';     // Importa la pantalla principal definida en otro archivo

void main() {
  runApp(const MyApp()); // Punto de entrada de la app, inicia con el widget raíz MyApp
}

// Widget raíz de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Administrador de Tareas', // Título de la app

      // --- MODIFICACIÓN AQUÍ ---
      theme: ThemeData(
        // Usamos un esquema de color moderno basado en un color semilla
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple, // Puedes cambiar el color base aquí (ej. Colors.blue)
          brightness: Brightness.light, // Tema claro
        ),
        useMaterial3: true, // Activa Material Design 3 para un estilo más moderno
      ),
      // --- FIN DE LA MODIFICACIÓN ---

      debugShowCheckedModeBanner: false, // Oculta la etiqueta "DEBUG" en la esquina superior derecha
      home: const HomeScreen(), // Define la pantalla inicial de la app
    );
  }
}