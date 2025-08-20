import 'package:flutter/material.dart';
import '../models/producto.dart';

class CarritoProvider with ChangeNotifier {
  final Map<Producto, int> _items = {};

  Map<Producto, int> get items => _items;

  void agregarProducto(Producto producto) {
    if (_items.containsKey(producto)) {
      _items[producto] = _items[producto]! + 1;
    } else {
      _items[producto] = 1;
    }
    notifyListeners();
  }

  void eliminarProducto(Producto producto) {
    if (_items.containsKey(producto)) {
      if (_items[producto]! > 1) {
        _items[producto] = _items[producto]! - 1;
      } else {
        _items.remove(producto);
      }
      notifyListeners();
    }
  }

  void vaciarCarrito() {
    _items.clear();
    notifyListeners();
  }

  double get total => _items.keys.fold(0.0, (sum, item) => sum + item.precio * _items[item]!);
}
