import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/resena.dart';
import '../repositories/resena_repository.dart';

final resenaRepositoryProvider = Provider<ResenaRepository>((ref) {
  return ResenaRepository();
});

final resenasPorProductoProvider = StreamProvider.family<List<Resena>, String>((ref, productoId) {
  final repository = ref.read(resenaRepositoryProvider);
  return repository.obtenerResenasPorProducto(productoId);
});

final estadisticasProductoProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, productoId) {
  final repository = ref.read(resenaRepositoryProvider);
  return repository.obtenerEstadisticasProducto(productoId);
});

final resenasUsuarioProvider = StreamProvider.family<List<Resena>, String>((ref, usuarioId) {
  final repository = ref.read(resenaRepositoryProvider);
  return repository.obtenerResenasPorUsuario(usuarioId);
});

final resenaNotifierProvider = StateNotifierProvider<ResenaNotifier, AsyncValue<void>>((ref) {
  return ResenaNotifier(ref.read(resenaRepositoryProvider));
});

class ResenaNotifier extends StateNotifier<AsyncValue<void>> {
  final ResenaRepository _repository;

  ResenaNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> agregarResena(Resena resena) async {
    state = const AsyncValue.loading();
    try {
      final resultado = await _repository.agregarResena(resena);
      if (resultado) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Error al agregar la reseña', StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> verificarUsuarioYaReseno(String productoId, String usuarioId) async {
    try {
      return await _repository.usuarioYaReseno(productoId, usuarioId);
    } catch (e) {
      return false;
    }
  }

  Future<void> eliminarResena(String resenaId) async {
    state = const AsyncValue.loading();
    try {
      final resultado = await _repository.eliminarResena(resenaId);
      if (resultado) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Error al eliminar la reseña', StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
