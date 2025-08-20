import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/producto.dart';
import '../models/cupon.dart';

class CarritoItem {
  final Producto producto;
  final int cantidad;
  final DateTime fechaAgregado;
  
  CarritoItem({
    required this.producto,
    required this.cantidad,
    required this.fechaAgregado,
  });
  
  CarritoItem copyWith({
    Producto? producto,
    int? cantidad,
    DateTime? fechaAgregado,
  }) {
    return CarritoItem(
      producto: producto ?? this.producto,
      cantidad: cantidad ?? this.cantidad,
      fechaAgregado: fechaAgregado ?? this.fechaAgregado,
    );
  }
  
  double get subtotal => producto.precio * cantidad;
}

class CarritoState {
  final Map<String, CarritoItem> items;
  final Cupon? cuponAplicado;
  final double descuentoCupon;
  final double costoEnvio;
  final bool envioGratis;
  
  CarritoState({
    required this.items,
    this.cuponAplicado,
    this.descuentoCupon = 0.0,
    this.costoEnvio = 15.0,
    this.envioGratis = false,
  });
  
  CarritoState copyWith({
    Map<String, CarritoItem>? items,
    Cupon? cuponAplicado,
    double? descuentoCupon,
    double? costoEnvio,
    bool? envioGratis,
    bool limpiarCupon = false,
  }) {
    return CarritoState(
      items: items ?? this.items,
      cuponAplicado: limpiarCupon ? null : (cuponAplicado ?? this.cuponAplicado),
      descuentoCupon: limpiarCupon ? 0.0 : (descuentoCupon ?? this.descuentoCupon),
      costoEnvio: costoEnvio ?? this.costoEnvio,
      envioGratis: limpiarCupon ? false : (envioGratis ?? this.envioGratis),
    );
  }
  
  double get subtotal {
    return items.values.fold(0.0, (total, item) => total + item.subtotal);
  }
  
  double get descuento {
    return descuentoCupon;
  }
  
  double get totalEnvio {
    return envioGratis ? 0.0 : costoEnvio;
  }
  
  double get total {
    return subtotal - descuento + totalEnvio;
  }
  
  int get cantidadTotal {
    return items.values.fold(0, (total, item) => total + item.cantidad);
  }
  
  bool tieneProducto(String productoId) {
    return items.containsKey(productoId);
  }
  
  int cantidadProducto(String productoId) {
    return items[productoId]?.cantidad ?? 0;
  }

  List<String> get categoriasCarrito {
    return items.values.map((item) => item.producto.categoriaId).toSet().toList();
  }

  List<String> get productosCarrito {
    return items.keys.toList();
  }
  
  bool get estaVacio => items.isEmpty;
}

class CarritoNotifier extends StateNotifier<CarritoState> {
  CarritoNotifier() : super(CarritoState(items: {}));

  void agregarProducto(Producto producto, {int cantidad = 1}) {
    final currentItems = Map<String, CarritoItem>.from(state.items);
    final key = producto.id;
    
    if (currentItems.containsKey(key)) {
      final existingItem = currentItems[key]!;
      currentItems[key] = existingItem.copyWith(
        cantidad: existingItem.cantidad + cantidad,
      );
    } else {
      currentItems[key] = CarritoItem(
        producto: producto,
        cantidad: cantidad,
        fechaAgregado: DateTime.now(),
      );
    }
    state = state.copyWith(items: currentItems);
  }

  void actualizarCantidad(String productoId, int nuevaCantidad) {
    final currentItems = Map<String, CarritoItem>.from(state.items);
    
    if (nuevaCantidad <= 0) {
      currentItems.remove(productoId);
    } else if (currentItems.containsKey(productoId)) {
      final existingItem = currentItems[productoId]!;
      currentItems[productoId] = existingItem.copyWith(cantidad: nuevaCantidad);
    }
    
    state = state.copyWith(items: currentItems);
  }

  void eliminarProducto(String productoId) {
    final currentItems = Map<String, CarritoItem>.from(state.items);
    currentItems.remove(productoId);
    state = state.copyWith(items: currentItems);
  }
  
  void quitarProducto(String productoId) {
    eliminarProducto(productoId);
  }
  
  void reducirCantidad(String productoId) {
    final currentItems = Map<String, CarritoItem>.from(state.items);
    if (currentItems.containsKey(productoId)) {
      final existingItem = currentItems[productoId]!;
      if (existingItem.cantidad > 1) {
        currentItems[productoId] = existingItem.copyWith(
          cantidad: existingItem.cantidad - 1,
        );
      } else {
        currentItems.remove(productoId);
      }
      state = state.copyWith(items: currentItems);
    }
  }

  void aplicarCupon(Cupon cupon, double descuento) {
    final envioGratis = cupon.tipo == TipoCupon.envioGratis;
    state = state.copyWith(
      cuponAplicado: cupon,
      descuentoCupon: descuento,
      envioGratis: envioGratis,
    );
  }
  
  void removerCupon() {
    state = state.copyWith(limpiarCupon: true);
  }
  
  void quitarCupon() {
    removerCupon();
  }

  void vaciarCarrito() {
    state = CarritoState(items: {});
  }
  
  void limpiarCarrito() {
    vaciarCarrito();
  }
  
  bool tieneProducto(String productoId) {
    return state.items.containsKey(productoId);
  }
  
  int cantidadProducto(String productoId) {
    return state.items[productoId]?.cantidad ?? 0;
  }
}

final carritoProvider = StateNotifierProvider<CarritoNotifier, CarritoState>((ref) {
  return CarritoNotifier();
});
