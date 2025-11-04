// lib/services/database_helper.dart

import 'dart:convert'; // Para convertir entre JSON y objetos Dart
import 'package:http/http.dart' as http; // Cliente HTTP para hacer peticiones
import '../models/tarea.dart'; // Modelo de datos Tarea

// Servicio que interactúa con la API REST de tareas
class ApiService {
  // URL base de la API dummyjson
  final String _baseUrl = "https://dummyjson.com/todos";

  // 📥 Leer tareas (GET)
  Future<List<Tarea>> getTareas() async {
    final response = await http.get(Uri.parse(_baseUrl)); // Petición GET

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body); // Decodifica el JSON
      List<dynamic> todos = data['todos']; // Extrae la lista de tareas
      return todos.map((json) => Tarea.fromJson(json)).toList(); // Convierte cada tarea a objeto Tarea
    } else {
      throw Exception('Falló al cargar las tareas'); // Manejo de error
    }
  }

  // ➕ Crear nueva tarea (POST)
  Future<Tarea> addTarea(String titulo) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/add'), // Endpoint para agregar
      headers: {'Content-Type': 'application/json'}, // Encabezado JSON
      body: json.encode({
        'todo': titulo,         // Título de la tarea
        'completed': false,     // Estado inicial
        'userId': 1,            // ID de usuario ficticio
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Tarea.fromJson(json.decode(response.body)); // Devuelve la tarea creada
    } else {
      throw Exception('Falló al agregar la tarea');
    }
  }

  // 🔄 Actualizar tarea (PUT)
  Future<Tarea> updateTarea(int id, bool completado) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/$id'), // Endpoint con ID de la tarea
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'completed': completado, // Nuevo estado
      }),
    );

    if (response.statusCode == 200) {
      return Tarea.fromJson(json.decode(response.body)); // Devuelve la tarea actualizada
    } else {
      throw Exception('Falló al actualizar la tarea');
    }
  }

  // 🗑️ Eliminar tarea (DELETE)
  Future<void> deleteTarea(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'), // Endpoint con ID de la tarea
    );

    if (response.statusCode != 200) {
      throw Exception('Falló al eliminar la tarea');
    }
    // dummyjson devuelve el objeto eliminado, pero no lo usamos
  }
}