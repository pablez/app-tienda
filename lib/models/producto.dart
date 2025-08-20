import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;
  final String categoriaId;
  final String imagenUrl;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.categoriaId,
    this.imagenUrl = '',
  });

  // Constructor para crear un objeto Producto desde un documento de Firestore
  factory Producto.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Producto(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'] ?? '',
      precio: (data['precio'] ?? 0.0).toDouble(),
      stock: (data['stock'] ?? 0).toInt(),
      categoriaId: data['categoriaId'] ?? '',
      imagenUrl: data['imagenUrl'] ?? '',
    );
  }

  // Método para convertir el objeto a un mapa para Firestore
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'categoriaId': categoriaId,
      'imagenUrl': imagenUrl,
    };
  }
}