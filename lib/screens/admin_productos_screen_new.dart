import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../repositories/producto_repository.dart';

class AdminProductosScreen extends ConsumerWidget {
  const AdminProductosScreen({Key? key}) : super(key: key);

  void _mostrarDialogoProducto(BuildContext context, WidgetRef ref, {Producto? producto}) {
    final nombreController = TextEditingController(text: producto?.nombre ?? '');
    final descripcionController = TextEditingController(text: producto?.descripcion ?? '');
    final precioController = TextEditingController(text: producto?.precio.toString() ?? '');
    final stockController = TextEditingController(text: producto?.stock.toString() ?? '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(producto == null ? 'Agregar Producto' : 'Editar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: descripcionController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                TextField(
                  controller: precioController,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nombre = nombreController.text.trim();
                final descripcion = descripcionController.text.trim();
                final precio = double.tryParse(precioController.text) ?? 0.0;
                final stock = int.tryParse(stockController.text) ?? 0;
                final repo = ref.read(productoRepositoryProvider);
                if (producto == null) {
                  await repo.agregarProducto(Producto(
                    id: '',
                    nombre: nombre,
                    descripcion: descripcion,
                    precio: precio,
                    stock: stock,
                    categoriaId: 'general', // Categoría por defecto
                  ));
                } else {
                  await repo.actualizarProducto(producto.id, {
                    'nombre': nombre,
                    'descripcion': descripcion,
                    'precio': precio,
                    'stock': stock,
                  });
                }
                Navigator.of(context).pop();
              },
              child: Text(producto == null ? 'Agregar' : 'Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productosAsync = ref.watch(productosStreamProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Gestor de Productos', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Agregar producto',
            onPressed: () => _mostrarDialogoProducto(context, ref),
          ),
        ],
      ),
      body: productosAsync.when(
        data: (productos) => productos.isEmpty
            ? const Center(child: Text('No hay productos registrados.'))
            : ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: productos.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final producto = productos[index];
                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: Text(
                          producto.nombre.isNotEmpty ? producto.nombre[0].toUpperCase() : '?',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent),
                        ),
                      ),
                      title: Text(producto.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(producto.descripcion),
                          Text('Precio: \$${producto.precio.toStringAsFixed(2)}'),
                          Text('Stock: ${producto.stock}'),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            tooltip: 'Editar',
                            onPressed: () => _mostrarDialogoProducto(context, ref, producto: producto),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Eliminar',
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Eliminar producto'),
                                  content: const Text('¿Estás seguro de eliminar este producto?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: const Text('Cancelar'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.of(context).pop(true),
                                      child: const Text('Eliminar'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await ref.read(productoRepositoryProvider).eliminarProducto(producto.id);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
