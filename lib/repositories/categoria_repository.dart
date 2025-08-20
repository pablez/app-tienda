import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/categoria.dart';

class CategoriaRepository {
  final CollectionReference _categorias = FirebaseFirestore.instance.collection('categorias');

  // Obtener todas las categorías
  Stream<List<Categoria>> obtenerCategorias() {
    return _categorias.orderBy('nombre').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Categoria.fromFirestore(doc)).toList();
    });
  }

  // Obtener una categoría por ID
  Future<Categoria?> obtenerCategoriaPorId(String id) async {
    try {
      DocumentSnapshot doc = await _categorias.doc(id).get();
      if (doc.exists) {
        return Categoria.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error al obtener categoría: $e');
      return null;
    }
  }

  // Agregar una nueva categoría
  Future<bool> agregarCategoria(Categoria categoria) async {
    try {
      await _categorias.add(categoria.toMap());
      return true;
    } catch (e) {
      print('Error al agregar categoría: $e');
      return false;
    }
  }

  // Actualizar una categoría
  Future<bool> actualizarCategoria(Categoria categoria) async {
    try {
      await _categorias.doc(categoria.id).update(categoria.toMap());
      return true;
    } catch (e) {
      print('Error al actualizar categoría: $e');
      return false;
    }
  }

  // Eliminar una categoría
  Future<bool> eliminarCategoria(String id) async {
    try {
      await _categorias.doc(id).delete();
      return true;
    } catch (e) {
      print('Error al eliminar categoría: $e');
      return false;
    }
  }

  // Crear categorías por defecto si no existen
  Future<void> crearCategoriasDefecto() async {
    try {
      QuerySnapshot snapshot = await _categorias.get();
      if (snapshot.docs.isEmpty) {
        List<Categoria> categoriasDefecto = [
          Categoria(
            id: '', 
            nombre: 'Electrónicos', 
            descripcion: 'Dispositivos y gadgets electrónicos',
            icono: 'devices',
            color: '#2196F3'
          ),
          Categoria(
            id: '', 
            nombre: 'Ropa', 
            descripcion: 'Vestimenta y accesorios de moda',
            icono: 'checkroom',
            color: '#E91E63'
          ),
          Categoria(
            id: '', 
            nombre: 'Hogar', 
            descripcion: 'Artículos para el hogar y decoración',
            icono: 'home',
            color: '#FF9800'
          ),
          Categoria(
            id: '', 
            nombre: 'Deportes', 
            descripcion: 'Equipamiento deportivo y fitness',
            icono: 'sports_soccer',
            color: '#4CAF50'
          ),
          Categoria(
            id: '', 
            nombre: 'Libros', 
            descripcion: 'Literatura y material educativo',
            icono: 'menu_book',
            color: '#9C27B0'
          ),
        ];

        for (Categoria categoria in categoriasDefecto) {
          await _categorias.add(categoria.toMap());
        }
      }
    } catch (e) {
      print('Error al crear categorías por defecto: $e');
    }
  }
}
