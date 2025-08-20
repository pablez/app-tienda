import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cupon.dart';
import '../repositories/cupon_repository.dart';

class CuponesState {
  final List<Cupon> cuponesDisponibles;
  final Cupon? cuponActual;
  final bool cargando;
  final String? error;

  CuponesState({
    this.cuponesDisponibles = const [],
    this.cuponActual,
    this.cargando = false,
    this.error,
  });

  CuponesState copyWith({
    List<Cupon>? cuponesDisponibles,
    Cupon? cuponActual,
    bool? cargando,
    String? error,
    bool limpiarCupon = false,
  }) {
    return CuponesState(
      cuponesDisponibles: cuponesDisponibles ?? this.cuponesDisponibles,
      cuponActual: limpiarCupon ? null : (cuponActual ?? this.cuponActual),
      cargando: cargando ?? this.cargando,
      error: error,
    );
  }
}

class CuponesNotifier extends StateNotifier<CuponesState> {
  final CuponRepository _repository;

  CuponesNotifier(this._repository) : super(CuponesState());

  // Cargar cupones disponibles
  Future<void> cargarCuponesDisponibles() async {
    state = state.copyWith(cargando: true, error: null);
    
    try {
      final cupones = await _repository.obtenerCuponesActivos();
      state = state.copyWith(
        cuponesDisponibles: cupones,
        cargando: false,
      );
    } catch (e) {
      state = state.copyWith(
        cargando: false,
        error: 'Error cargando cupones: $e',
      );
    }
  }

  // Validar y aplicar cupón
  Future<ValidationResult> validarYAplicarCupon(
    String codigo,
    double subtotal,
    List<String> categoriasCarrito,
    List<String> productosCarrito,
  ) async {
    state = state.copyWith(cargando: true, error: null);
    
    try {
      final resultado = await _repository.validarCupon(
        codigo,
        subtotal,
        categoriasCarrito,
        productosCarrito,
      );

      if (resultado.valido && resultado.cupon != null) {
        state = state.copyWith(
          cuponActual: resultado.cupon,
          cargando: false,
        );
      } else {
        state = state.copyWith(
          cargando: false,
          error: resultado.mensaje,
        );
      }

      return resultado;
    } catch (e) {
      state = state.copyWith(
        cargando: false,
        error: 'Error validando cupón: $e',
      );
      
      return ValidationResult(
        valido: false,
        mensaje: 'Error validando cupón',
      );
    }
  }

  // Quitar cupón actual
  void quitarCupon() {
    state = state.copyWith(limpiarCupon: true);
  }

  // Marcar cupón como usado
  Future<void> marcarCuponComoUsado() async {
    if (state.cuponActual != null) {
      try {
        await _repository.incrementarUsoCupon(state.cuponActual!.id);
        state = state.copyWith(limpiarCupon: true);
      } catch (e) {
        print('Error marcando cupón como usado: $e');
      }
    }
  }

  // Inicializar cupones de ejemplo
  Future<void> inicializarCuponesEjemplo() async {
    try {
      await _repository.inicializarCuponesEjemplo();
      await cargarCuponesDisponibles();
    } catch (e) {
      state = state.copyWith(error: 'Error inicializando cupones: $e');
    }
  }

  // Crear nuevo cupón (para administradores)
  Future<bool> crearCupon(Cupon cupon) async {
    state = state.copyWith(cargando: true, error: null);
    
    try {
      await _repository.crearCupon(cupon);
      await cargarCuponesDisponibles();
      return true;
    } catch (e) {
      state = state.copyWith(
        cargando: false,
        error: 'Error creando cupón: $e',
      );
      return false;
    }
  }

  // Limpiar error
  void limpiarError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final cuponRepositoryProvider = Provider<CuponRepository>((ref) {
  return CuponRepository();
});

final cuponesProvider = StateNotifierProvider<CuponesNotifier, CuponesState>((ref) {
  final repository = ref.watch(cuponRepositoryProvider);
  return CuponesNotifier(repository);
});

// Provider para obtener cupones disponibles
final cuponesDisponiblesProvider = FutureProvider<List<Cupon>>((ref) async {
  final repository = ref.watch(cuponRepositoryProvider);
  return repository.obtenerCuponesActivos();
});
