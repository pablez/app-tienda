import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';

class ProductoRepository {
  final _productosRef = FirebaseFirestore.instance.collection('productos');

  Stream<List<Producto>> getProductos() {
    return _productosRef.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Producto.fromFirestore(doc)).toList());
  }

  Future<void> agregarProducto(Producto producto) async {
    await _productosRef.add(producto.toMap());
  }

  Future<void> actualizarProducto(String id, Map<String, dynamic> data) async {
    await _productosRef.doc(id).update(data);
  }

  Future<void> eliminarProducto(String id) async {
    await _productosRef.doc(id).delete();
  }
}
