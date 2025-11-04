// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/tarea.dart';               // Modelo de datos Tarea
import '../services/database_helper.dart';  // Servicio de API
import 'task_form_screen.dart';             // Pantalla para agregar tareas

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService(); // Instancia del servicio de API

  List<Tarea> _tareas = [];     // Lista de tareas
  bool _isLoading = true;       // Estado de carga
  String? _error;               // Mensaje de error (si ocurre)

  @override
  void initState() {
    super.initState();
    _loadTareas(); // Carga inicial de tareas al iniciar la pantalla
  }

  // Carga las tareas desde la API
  void _loadTareas() async {
    try {
      final tareas = await _apiService.getTareas();
      setState(() {
        _tareas = tareas;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Navega al formulario para agregar una nueva tarea
  void _navigateToForm() async {
    final nuevaTarea = await Navigator.push<Tarea>(
      context,
      MaterialPageRoute(builder: (context) => TaskFormScreen()),
    );

    if (nuevaTarea != null) {
      setState(() {
        _tareas.insert(0, nuevaTarea); // Inserta la nueva tarea al inicio
      });
    }
  }

  // Actualiza el estado de completado de una tarea
  void _updateTareaEstado(Tarea tarea, bool? newValue) async {
    if (newValue == null) return;
    setState(() {
      final index = _tareas.indexWhere((t) => t.id == tarea.id);
      if (index != -1) {
        _tareas[index] = tarea.copyWith(completado: newValue);
      }
    });

    try {
      await _apiService.updateTarea(tarea.id, newValue);
    } catch (e) {
      print('Error esperado de API (ignorado por simulación): ${e.toString()}');
    }
  }

  // Elimina una tarea con confirmación
  void _deleteTarea(int id) async {
    bool? confirmar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      setState(() {
        _tareas.removeWhere((t) => t.id == id);
      });
      try {
        await _apiService.deleteTarea(id);
      } catch (e) {
        print('Error esperado de API (ignorado por simulación): ${e.toString()}');
      }
    }
  }

  // Construye el cuerpo de la pantalla según el estado
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }

    if (_tareas.isEmpty) {
      return const Center(child: Text('No hay tareas. Añade una.'));
    }

    // Lista de tareas
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      itemCount: _tareas.length,
      itemBuilder: (context, index) {
        final tarea = _tareas[index];
        final bool completado = tarea.completado;

        return Card(
          elevation: 2.0,
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: ListTile(
            leading: Checkbox(
              value: completado,
              onChanged: (bool? newValue) {
                _updateTareaEstado(tarea, newValue);
              },
              activeColor: Theme.of(context).primaryColor,
            ),
            title: Text(
              tarea.titulo,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                decoration: completado
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                color: completado ? Colors.grey[500] : Colors.black87,
              ),
            ),
            subtitle: Text(
              completado ? 'Completado' : 'Pendiente',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                fontSize: 12,
                color: completado ? Colors.green[600] : Colors.orange[800],
              ),
            ),
            trailing: IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _deleteTarea(tarea.id),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrador de Tareas'),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToForm,
        child: const Icon(Icons.add),
        tooltip: 'Agregar Tarea',
      ),
    );
  }
}