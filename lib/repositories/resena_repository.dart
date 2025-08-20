import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/resena.dart';

class ResenaRepository {
  final CollectionReference _resenas = FirebaseFirestore.instance.collection('resenas');

  // Obtener reseñas de un producto específico
  Stream<List<Resena>> obtenerResenasPorProducto(String productoId) {
    return _resenas
        .where('productoId', isEqualTo: productoId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Resena.fromFirestore(doc)).toList();
    });
  }

  // Obtener estadísticas de reseñas para un producto
  Future<Map<String, dynamic>> obtenerEstadisticasProducto(String productoId) async {
    try {
      QuerySnapshot snapshot = await _resenas
          .where('productoId', isEqualTo: productoId)
          .get();

      if (snapshot.docs.isEmpty) {
        return {
          'promedioCalificacion': 0.0,
          'totalResenas': 0,
          'distribucionEstrellas': {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
        };
      }

      List<int> calificaciones = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['calificacion'] as int)
          .toList();

      double promedio = calificaciones.fold(0, (sum, cal) => sum + cal) / calificaciones.length;
      
      Map<int, int> distribucion = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      for (int cal in calificaciones) {
        distribucion[cal] = (distribucion[cal] ?? 0) + 1;
      }

      return {
        'promedioCalificacion': promedio,
        'totalResenas': calificaciones.length,
        'distribucionEstrellas': distribucion,
      };
    } catch (e) {
      print('Error al obtener estadísticas: $e');
      return {
        'promedioCalificacion': 0.0,
        'totalResenas': 0,
        'distribucionEstrellas': {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      };
    }
  }

  // Agregar una nueva reseña
  Future<bool> agregarResena(Resena resena) async {
    try {
      await _resenas.add(resena.toMap());
      return true;
    } catch (e) {
      print('Error al agregar reseña: $e');
      return false;
    }
  }

  // Verificar si un usuario ya escribió una reseña para un producto
  Future<bool> usuarioYaReseno(String productoId, String usuarioId) async {
    try {
      QuerySnapshot snapshot = await _resenas
          .where('productoId', isEqualTo: productoId)
          .where('usuarioId', isEqualTo: usuarioId)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error al verificar reseña existente: $e');
      return false;
    }
  }

  // Obtener reseñas de un usuario específico
  Stream<List<Resena>> obtenerResenasPorUsuario(String usuarioId) {
    return _resenas
        .where('usuarioId', isEqualTo: usuarioId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Resena.fromFirestore(doc)).toList();
    });
  }

  // Eliminar una reseña
  Future<bool> eliminarResena(String resenaId) async {
    try {
      await _resenas.doc(resenaId).delete();
      return true;
    } catch (e) {
      print('Error al eliminar reseña: $e');
      return false;
    }
  }

  // Actualizar una reseña
  Future<bool> actualizarResena(String resenaId, Map<String, dynamic> datos) async {
    try {
      await _resenas.doc(resenaId).update(datos);
      return true;
    } catch (e) {
      print('Error al actualizar reseña: $e');
      return false;
    }
  }
}
