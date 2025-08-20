import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cupon.dart';

class CuponRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'cupones';

  // Obtener cupón por código
  Future<Cupon?> obtenerCuponPorCodigo(String codigo) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('codigo', isEqualTo: codigo.toUpperCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return null;
      }

      final doc = querySnapshot.docs.first;
      return Cupon.fromJson({...doc.data(), 'id': doc.id});
    } catch (e) {
      print('Error obteniendo cupón: $e');
      return null;
    }
  }

  // Validar y aplicar cupón
  Future<ValidationResult> validarCupon(
    String codigo,
    double subtotal,
    List<String> categoriasCarrito,
    List<String> productosCarrito,
  ) async {
    try {
      final cupon = await obtenerCuponPorCodigo(codigo);
      
      if (cupon == null) {
        return ValidationResult(
          valido: false,
          mensaje: 'Cupón no encontrado',
        );
      }

      if (!cupon.esValido) {
        if (!cupon.activo) {
          return ValidationResult(
            valido: false,
            mensaje: 'Este cupón ya no está activo',
          );
        }
        
        if (DateTime.now().isAfter(cupon.fechaExpiracion)) {
          return ValidationResult(
            valido: false,
            mensaje: 'Este cupón ha expirado',
          );
        }
        
        if (cupon.usosMaximos != -1 && cupon.usosActuales >= cupon.usosMaximos) {
          return ValidationResult(
            valido: false,
            mensaje: 'Este cupón ha alcanzado su límite de usos',
          );
        }
      }

      if (!cupon.puedeAplicarseA(subtotal, categoriasCarrito, productosCarrito)) {
        if (subtotal < cupon.montoMinimo) {
          return ValidationResult(
            valido: false,
            mensaje: 'Monto mínimo requerido: Bs. ${cupon.montoMinimo.toStringAsFixed(2)}',
          );
        }
        
        return ValidationResult(
          valido: false,
          mensaje: 'Este cupón no se puede aplicar a los productos seleccionados',
        );
      }

      final descuento = cupon.calcularDescuento(subtotal);
      
      return ValidationResult(
        valido: true,
        mensaje: 'Cupón aplicado exitosamente',
        cupon: cupon,
        descuento: descuento,
      );
    } catch (e) {
      print('Error validando cupón: $e');
      return ValidationResult(
        valido: false,
        mensaje: 'Error al validar el cupón',
      );
    }
  }

  // Incrementar uso del cupón
  Future<void> incrementarUsoCupon(String cuponId) async {
    try {
      await _firestore.collection(_collection).doc(cuponId).update({
        'usosActuales': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementando uso de cupón: $e');
    }
  }

  // Obtener todos los cupones activos
  Future<List<Cupon>> obtenerCuponesActivos() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('activo', isEqualTo: true)
          .where('fechaExpiracion', isGreaterThan: DateTime.now().toIso8601String())
          .orderBy('fechaExpiracion')
          .get();

      return querySnapshot.docs
          .map((doc) => Cupon.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      print('Error obteniendo cupones activos: $e');
      return [];
    }
  }

  // Crear cupón (para administradores)
  Future<void> crearCupon(Cupon cupon) async {
    try {
      await _firestore.collection(_collection).add(cupon.toJson());
    } catch (e) {
      print('Error creando cupón: $e');
      rethrow;
    }
  }

  // Actualizar cupón
  Future<void> actualizarCupon(String cuponId, Cupon cupon) async {
    try {
      await _firestore.collection(_collection).doc(cuponId).update(cupon.toJson());
    } catch (e) {
      print('Error actualizando cupón: $e');
      rethrow;
    }
  }

  // Eliminar cupón
  Future<void> eliminarCupon(String cuponId) async {
    try {
      await _firestore.collection(_collection).doc(cuponId).delete();
    } catch (e) {
      print('Error eliminando cupón: $e');
      rethrow;
    }
  }

  // Inicializar cupones de ejemplo
  Future<void> inicializarCuponesEjemplo() async {
    try {
      final cuponesEjemplo = [
        Cupon(
          id: '',
          codigo: 'BIENVENIDO10',
          nombre: 'Descuento de Bienvenida',
          descripcion: '10% de descuento en tu primera compra',
          tipo: TipoCupon.porcentaje,
          valor: 10.0,
          montoMinimo: 50.0,
          usosMaximos: 100,
          fechaInicio: DateTime.now(),
          fechaExpiracion: DateTime.now().add(const Duration(days: 30)),
        ),
        Cupon(
          id: '',
          codigo: 'NAVIDAD25',
          nombre: 'Promoción Navideña',
          descripcion: '25% de descuento en productos seleccionados',
          tipo: TipoCupon.porcentaje,
          valor: 25.0,
          montoMinimo: 100.0,
          usosMaximos: 50,
          fechaInicio: DateTime.now(),
          fechaExpiracion: DateTime.now().add(const Duration(days: 60)),
        ),
        Cupon(
          id: '',
          codigo: 'FIJO20',
          nombre: 'Descuento Fijo',
          descripcion: 'Bs. 20 de descuento en compras mayores a Bs. 150',
          tipo: TipoCupon.montoFijo,
          valor: 20.0,
          montoMinimo: 150.0,
          usosMaximos: -1,
          fechaInicio: DateTime.now(),
          fechaExpiracion: DateTime.now().add(const Duration(days: 90)),
        ),
      ];

      for (final cupon in cuponesEjemplo) {
        // Verificar si ya existe
        final existente = await obtenerCuponPorCodigo(cupon.codigo);
        if (existente == null) {
          await crearCupon(cupon);
        }
      }
    } catch (e) {
      print('Error inicializando cupones de ejemplo: $e');
    }
  }
}

class ValidationResult {
  final bool valido;
  final String mensaje;
  final Cupon? cupon;
  final double descuento;

  ValidationResult({
    required this.valido,
    required this.mensaje,
    this.cupon,
    this.descuento = 0.0,
  });
}
