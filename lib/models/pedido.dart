import 'package:cloud_firestore/cloud_firestore.dart';

class Pedido {
  final String id;
  final String estado;
  final DateTime fecha;
  final List<Map<String, dynamic>> productos;

  Pedido({
    required this.id,
    required this.estado,
    required this.fecha,
    required this.productos,
  });

  // Constructor para crear un objeto Pedido desde un documento de Firestore
  factory Pedido.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Pedido(
      id: doc.id,
      estado: data['estado'] ?? '',
      fecha: (data['fecha'] as Timestamp).toDate(),
      productos: List<Map<String, dynamic>>.from(data['productos'] ?? []),
    );
  }
}