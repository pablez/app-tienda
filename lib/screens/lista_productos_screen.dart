import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/producto.dart';
import '../providers/carrito_riverpod_provider.dart';
import '../providers/auth_provider.dart';
import 'carrito_screen.dart';
import 'historial_pedidos_screen.dart';
import 'admin_productos_screen.dart';
import 'profile_screen.dart';
import 'categorias_screen.dart';

class ListaProductosScreen extends ConsumerWidget {
  final String? categoriaId;
  final String? categoriaNombre;
  
  const ListaProductosScreen({
    Key? key, 
    this.categoriaId,
    this.categoriaNombre,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carrito = ref.watch(carritoProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: Text(
          categoriaNombre != null 
            ? 'Productos - $categoriaNombre' 
            : 'Catálogo de Productos', 
          style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            tooltip: 'Categorías',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const CategoriasScreen(),
              ));
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Mi Perfil',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Gestor de productos',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const AdminProductosScreen(),
              ));
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de pedidos',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const HistorialPedidosScreen(),
              ));
            },
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                tooltip: 'Carrito',
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const CarritoScreen(),
                  ));
                },
              ),
              if (!carrito.estaVacio)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      carrito.cantidadTotal.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: StreamBuilder<QuerySnapshot>(
          stream: categoriaId != null 
            ? FirebaseFirestore.instance
                .collection('productos')
                .where('categoriaId', isEqualTo: categoriaId)
                .snapshots()
            : FirebaseFirestore.instance.collection('productos').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Algo salió mal.'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final productos = snapshot.data!.docs.map((doc) => Producto.fromFirestore(doc)).toList();
            if (productos.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      categoriaNombre != null 
                        ? 'No hay productos en esta categoría'
                        : 'No hay productos disponibles',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }
            return ListView.separated(
              itemCount: productos.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final producto = productos[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blue[100],
                          child: Text(
                            producto.nombre.isNotEmpty ? producto.nombre[0].toUpperCase() : '?',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                producto.nombre,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                producto.descripcion,
                                style: const TextStyle(fontSize: 14, color: Colors.black54),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    'Precio: ',
                                    style: TextStyle(color: Colors.grey[700]),
                                  ),
                                  Text(
                                    '\$${producto.precio.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    'Stock: ',
                                    style: TextStyle(color: Colors.grey[700]),
                                  ),
                                  Text(
                                    producto.stock.toString(),
                                    style: TextStyle(
                                      color: producto.stock > 0 ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            ref.watch(carritoProvider).tieneProducto(producto.id) 
                              ? Icons.shopping_cart 
                              : Icons.add_shopping_cart,
                            color: ref.watch(carritoProvider).tieneProducto(producto.id)
                              ? Colors.green
                              : Colors.blueAccent,
                          ),
                          tooltip: ref.watch(carritoProvider).tieneProducto(producto.id)
                            ? 'En carrito (${ref.watch(carritoProvider).cantidadProducto(producto.id)})'
                            : 'Agregar al carrito',
                          onPressed: () {
                            ref.read(carritoProvider.notifier).agregarProducto(producto);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${producto.nombre} agregado al carrito'),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}