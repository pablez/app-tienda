import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/carrito_riverpod_provider.dart';
import '../providers/cupon_provider.dart';
import '../services/firestore_service.dart';
import 'cupones_screen.dart';

class CarritoScreen extends ConsumerStatefulWidget {
  const CarritoScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends ConsumerState<CarritoScreen> {
  final TextEditingController _cuponController = TextEditingController();
  bool _aplicandoCupon = false;

  @override
  void dispose() {
    _cuponController.dispose();
    super.dispose();
  }

  Future<void> _aplicarCupon() async {
    final codigo = _cuponController.text.trim();
    if (codigo.isEmpty) return;

    setState(() {
      _aplicandoCupon = true;
    });

    try {
      final carrito = ref.read(carritoProvider);
      final resultado = await ref.read(cuponesProvider.notifier).validarYAplicarCupon(
        codigo,
        carrito.subtotal,
        carrito.categoriasCarrito,
        carrito.productosCarrito,
      );

      if (resultado.valido && resultado.cupon != null) {
        // Aplicar cupón al carrito
        ref.read(carritoProvider.notifier).aplicarCupon(
          resultado.cupon!,
          resultado.descuento,
        );
        
        _cuponController.clear();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('¡${resultado.mensaje}!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(resultado.mensaje),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al validar el cupón'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    
    setState(() {
      _aplicandoCupon = false;
    });
  }

  Future<void> _realizarPedido() async {
    try {
      final carrito = ref.read(carritoProvider);
      if (carrito.items.isEmpty) return;

      // Marcar cupón como usado antes de crear el pedido
      if (carrito.cuponAplicado != null) {
        await ref.read(cuponesProvider.notifier).marcarCuponComoUsado();
      }

      await FirestoreService().crearPedido(carrito.items, carrito.total);
      ref.read(carritoProvider.notifier).limpiarCarrito();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido realizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al realizar pedido: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = ref.watch(carritoProvider);
    final items = carrito.items.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito de Compras'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.local_offer),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CuponesScreen(),
                ),
              );
            },
            tooltip: 'Ver cupones disponibles',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: carrito.estaVacio
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 100,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Tu carrito está vacío',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  // Lista de productos
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Imagen del producto
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey.shade200,
                                  ),
                                  child: item.producto.imagenUrl != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: Image.network(
                                            item.producto.imagenUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const Icon(Icons.image, size: 40),
                                          ),
                                        )
                                      : const Icon(Icons.image, size: 40),
                                ),
                                const SizedBox(width: 12),
                                
                                // Información del producto
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.producto.nombre,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Bs. ${item.producto.precio.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Colors.blue.shade600,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                
                                // Controles de cantidad
                                Column(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey.shade300),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: InkWell(
                                            onTap: () {
                                              if (item.cantidad > 1) {
                                                ref.read(carritoProvider.notifier)
                                                    .actualizarCantidad(item.producto.id, item.cantidad - 1);
                                              } else {
                                                ref.read(carritoProvider.notifier)
                                                    .quitarProducto(item.producto.id);
                                              }
                                            },
                                            child: const SizedBox(
                                              width: 32,
                                              height: 32,
                                              child: Icon(Icons.remove, size: 16),
                                            ),
                                          ),
                                        ),
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text(
                                            '${item.cantidad}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey.shade300),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: InkWell(
                                            onTap: () {
                                              ref.read(carritoProvider.notifier)
                                                  .actualizarCantidad(item.producto.id, item.cantidad + 1);
                                            },
                                            child: const SizedBox(
                                              width: 32,
                                              height: 32,
                                              child: Icon(Icons.add, size: 16),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Bs. ${(item.producto.precio * item.cantidad).toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Sección de cupón
                  Container(
                    margin: const EdgeInsets.all(16),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Código de descuento',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const CuponesScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.local_offer, size: 16),
                                  label: const Text(
                                    'Ver cupones',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _cuponController,
                                    decoration: InputDecoration(
                                      hintText: 'Ingresa tu código',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                    textCapitalization: TextCapitalization.characters,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: _aplicandoCupon ? null : _aplicarCupon,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade600,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: _aplicandoCupon
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('Aplicar'),
                                ),
                              ],
                            ),
                            if (carrito.cuponAplicado != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  border: Border.all(color: Colors.green.shade300),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle, 
                                         color: Colors.green.shade600, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Cupón "${carrito.cuponAplicado!.codigo}" aplicado',
                                            style: TextStyle(
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Text(
                                            carrito.cuponAplicado!.nombre,
                                            style: TextStyle(
                                              color: Colors.green.shade600,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        ref.read(carritoProvider.notifier).quitarCupon();
                                        ref.read(cuponesProvider.notifier).quitarCupon();
                                        _cuponController.clear();
                                      },
                                      child: Text(
                                        'Quitar',
                                        style: TextStyle(color: Colors.red.shade600),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  // Resumen de precios
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Subtotal:'),
                                Text('Bs. ${carrito.subtotal.toStringAsFixed(2)}'),
                              ],
                            ),
                            if (carrito.descuento > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Descuento (${carrito.cuponAplicado?.codigo}):',
                                    style: TextStyle(color: Colors.green.shade700),
                                  ),
                                  Text(
                                    '- Bs. ${carrito.descuento.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Colors.green.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  carrito.envioGratis ? 'Envío (GRATIS):' : 'Envío:',
                                  style: TextStyle(
                                    color: carrito.envioGratis ? Colors.green.shade700 : null,
                                  ),
                                ),
                                Text(
                                  carrito.envioGratis 
                                      ? 'GRATIS'
                                      : 'Bs. ${carrito.totalEnvio.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: carrito.envioGratis ? Colors.green.shade700 : null,
                                    fontWeight: carrito.envioGratis ? FontWeight.w600 : null,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total:',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Bs. ${carrito.total.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  // Botón de realizar pedido
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _realizarPedido,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Realizar Pedido • Bs. ${carrito.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
