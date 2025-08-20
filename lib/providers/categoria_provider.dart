import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/categoria.dart';
import '../repositories/categoria_repository.dart';

final categoriaRepositoryProvider = Provider<CategoriaRepository>((ref) {
  return CategoriaRepository();
});

final categoriasProvider = StreamProvider<List<Categoria>>((ref) {
  final repository = ref.read(categoriaRepositoryProvider);
  return repository.obtenerCategorias();
});

final categoriaSeleccionadaProvider = StateProvider<String?>((ref) => null);

final categoriaPorIdProvider = FutureProvider.family<Categoria?, String>((ref, id) {
  final repository = ref.read(categoriaRepositoryProvider);
  return repository.obtenerCategoriaPorId(id);
});

final categoriasNotifierProvider = StateNotifierProvider<CategoriasNotifier, AsyncValue<void>>((ref) {
  return CategoriasNotifier(ref.read(categoriaRepositoryProvider));
});

class CategoriasNotifier extends StateNotifier<AsyncValue<void>> {
  final CategoriaRepository _repository;

  CategoriasNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> agregarCategoria(Categoria categoria) async {
    state = const AsyncValue.loading();
    try {
      final resultado = await _repository.agregarCategoria(categoria);
      if (resultado) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Error al agregar la categoría', StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> actualizarCategoria(Categoria categoria) async {
    state = const AsyncValue.loading();
    try {
      final resultado = await _repository.actualizarCategoria(categoria);
      if (resultado) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Error al actualizar la categoría', StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> eliminarCategoria(String id) async {
    state = const AsyncValue.loading();
    try {
      final resultado = await _repository.eliminarCategoria(id);
      if (resultado) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Error al eliminar la categoría', StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> crearCategoriasDefecto() async {
    state = const AsyncValue.loading();
    try {
      await _repository.crearCategoriasDefecto();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
