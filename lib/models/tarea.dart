// lib/models/tarea.dart 

class Tarea {
  final int id;
  final String titulo; // 'todo' en la API
  final bool completado; // 'completed' en la API

  Tarea({
    required this.id,
    required this.titulo,
    required this.completado,
  });

  // Factory constructor para crear una Tarea desde un JSON
  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: json['id'],
      titulo: json['todo'],
      completado: json['completed'],
    );
  }

  // Método para convertir la Tarea a JSON (útil para POST/PUT)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'todo': titulo,
      'completed': completado,
      'userId': 5, 
    };
  }

    // Método para crear una copia de la tarea con valores actualizados
    // Esto es útil para la funcionalidad de 'Actualizar (PUT)'
    Tarea copyWith({
    int? id,
    String? titulo,
    bool? completado,
  }) {
    return Tarea(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      completado: completado ?? this.completado,
    );
  }
}