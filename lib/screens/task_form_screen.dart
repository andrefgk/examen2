// lib/screens/task_form_screen.dart

import 'package:flutter/material.dart';
import '../models/tarea.dart';            // Importa el modelo de datos Tarea
import '../services/database_helper.dart'; // Importa el servicio de API

// Pantalla para crear una nueva tarea
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({Key? key}) : super(key: key);

  @override
  _TaskFormScreenState createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();               // Clave para validar el formulario
  final _tituloController = TextEditingController();     // Controlador para el campo de texto
  final ApiService _apiService = ApiService();           // Instancia del servicio de API
  bool _isLoading = false;                               // Estado de carga para mostrar spinner

  @override
  void dispose() {
    _tituloController.dispose(); // Libera el controlador al cerrar la pantalla
    super.dispose();
  }

  // Función que envía el formulario
  void _submitForm() async {
    // Valida que el campo Título no esté vacío
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Muestra el spinner de carga
      });

      try {
        // Llama a la API para crear una nueva tarea (POST)
        final nuevaTarea = await _apiService.addTarea(_tituloController.text);

        // Regresa a la pantalla anterior enviando la nueva tarea creada
        if (mounted) {
          Navigator.pop(context, nuevaTarea);
        }
      } catch (e) {
        setState(() {
          _isLoading = false; // Oculta el spinner si hay error
        });
        // Muestra un mensaje de error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Tarea'), // Título de la pantalla
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // Asocia el formulario con la clave de validación
          child: Column(
            children: [
              // Campo de texto para el título de la tarea
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título de la Tarea',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es obligatorio'; // Validación del campo
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Botón de guardar o spinner de carga
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submitForm,
                      child: const Text('Guardar Tarea'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}