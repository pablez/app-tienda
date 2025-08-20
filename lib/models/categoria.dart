import 'package:cloud_firestore/cloud_firestore.dart';

class Categoria {
  final String id;
  final String nombre;
  final String descripcion;
  final String icono; // Nombre del icono de Material Icons
  final String color; // Color en formato hex

  Categoria({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.icono,
    required this.color,
  });

  factory Categoria.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Categoria(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'] ?? '',
      icono: data['icono'] ?? 'category',
      color: data['color'] ?? '#2196F3',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'icono': icono,
      'color': color,
    };
  }
}
