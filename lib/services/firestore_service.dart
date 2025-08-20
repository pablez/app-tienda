import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';
import '../providers/carrito_riverpod_provider.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Método para crear un nuevo pedido
  Future<void> realizarPedido(Map<Producto, int> carritoItems) async {
    final CollectionReference pedidos = _firestore.collection('pedidos');
    final List<Map<String, dynamic>> productosPedido = [];

    // Mapear los productos del carrito a un formato que se pueda guardar en Firestore
    carritoItems.forEach((producto, cantidad) {
      productosPedido.add({
        'id': producto.id,
        'nombre': producto.nombre,
        'precio': producto.precio,
        'cantidad': cantidad,
      });
    });

    await pedidos.add({
      'estado': 'Pendiente',
      'fecha': Timestamp.now(),
      'productos': productosPedido,
    });
  }

  // Método alternativo para el nuevo formato de carrito
  Future<void> crearPedido(Map<String, CarritoItem> items, double total) async {
    final CollectionReference pedidos = _firestore.collection('pedidos');
    final List<Map<String, dynamic>> productosPedido = [];

    // Mapear los productos del carrito a un formato que se pueda guardar en Firestore
    items.forEach((key, carritoItem) {
      productosPedido.add({
        'id': carritoItem.producto.id,
        'nombre': carritoItem.producto.nombre,
        'precio': carritoItem.producto.precio,
        'cantidad': carritoItem.cantidad,
        'subtotal': carritoItem.subtotal,
      });
    });

    await pedidos.add({
      'estado': 'Pendiente',
      'fecha': Timestamp.now(),
      'productos': productosPedido,
      'total': total,
    });
  }
}
