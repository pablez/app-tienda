import 'package:cloud_firestore/cloud_firestore.dart';

class Resena {
  final String id;
  final String productoId;
  final String usuarioId;
  final String nombreUsuario;
  final String comentario;
  final int calificacion; // 1-5 estrellas
  final DateTime fecha;
  final bool esVerificada;

  Resena({
    required this.id,
    required this.productoId,
    required this.usuarioId,
    required this.nombreUsuario,
    required this.comentario,
    required this.calificacion,
    required this.fecha,
    this.esVerificada = false,
  });

  factory Resena.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Resena(
      id: doc.id,
      productoId: data['productoId'] ?? '',
      usuarioId: data['usuarioId'] ?? '',
      nombreUsuario: data['nombreUsuario'] ?? 'Usuario',
      comentario: data['comentario'] ?? '',
      calificacion: (data['calificacion'] ?? 1).toInt(),
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      esVerificada: data['esVerificada'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'usuarioId': usuarioId,
      'nombreUsuario': nombreUsuario,
      'comentario': comentario,
      'calificacion': calificacion,
      'fecha': fecha,
      'esVerificada': esVerificada,
    };
  }
}
