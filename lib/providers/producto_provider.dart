import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/producto.dart';
import '../repositories/producto_repository.dart';

final productoRepositoryProvider = Provider<ProductoRepository>((ref) {
  return ProductoRepository();
});

final productosStreamProvider = StreamProvider<List<Producto>>((ref) {
  final repo = ref.watch(productoRepositoryProvider);
  return repo.getProductos();
});
