import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/producto.dart';
import '../models/resena.dart';
import '../providers/resena_provider.dart';
import '../providers/user_provider.dart';

class ProductoResenasScreen extends ConsumerStatefulWidget {
  final Producto producto;

  const ProductoResenasScreen({
    super.key,
    required this.producto,
  });

  @override
  ConsumerState<ProductoResenasScreen> createState() => _ProductoResenasScreenState();
}

class _ProductoResenasScreenState extends ConsumerState<ProductoResenasScreen> {
  final TextEditingController _comentarioController = TextEditingController();
  int _calificacionSeleccionada = 5;
  bool _escribiendoResena = false;

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  Widget _buildStarRating(double rating, {double size = 16, Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, size: size, color: color ?? Colors.amber);
        } else if (index < rating) {
          return Icon(Icons.star_half, size: size, color: color ?? Colors.amber);
        } else {
          return Icon(Icons.star_border, size: size, color: color ?? Colors.grey);
        }
      }),
    );
  }

  Widget _buildRatingSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final star = index + 1;
        return IconButton(
          onPressed: () {
            setState(() {
              _calificacionSeleccionada = star;
            });
          },
          icon: Icon(
            star <= _calificacionSeleccionada ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 30,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resenasAsync = ref.watch(resenasPorProductoProvider(widget.producto.id));
    final estadisticasAsync = ref.watch(estadisticasProductoProvider(widget.producto.id));
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reseñas - ${widget.producto.nombre}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Estadísticas del producto
          estadisticasAsync.when(
            data: (stats) => Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${stats['promedioCalificacion'].toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStarRating(stats['promedioCalificacion'], size: 20),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${stats['totalResenas']} reseñas',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Distribución de estrellas
                  ...List.generate(5, (index) {
                    final stars = 5 - index;
                    final count = stats['distribucionEstrellas'][stars] ?? 0;
                    final total = stats['totalResenas'];
                    final percentage = total > 0 ? (count / total) : 0.0;
                    
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Text('$stars'),
                          const SizedBox(width: 4),
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: percentage,
                              backgroundColor: Colors.grey[300],
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('$count', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Container(
              margin: const EdgeInsets.all(16),
              child: Text('Error al cargar estadísticas: $error'),
            ),
          ),

          // Botón para escribir reseña
          if (currentUser != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _escribiendoResena = !_escribiendoResena;
                  });
                },
                icon: Icon(_escribiendoResena ? Icons.close : Icons.edit),
                label: Text(_escribiendoResena ? 'Cancelar' : 'Escribir Reseña'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _escribiendoResena ? Colors.grey : Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          // Formulario para nueva reseña
          if (_escribiendoResena)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blueAccent, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tu calificación:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  _buildRatingSelector(),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _comentarioController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Escribe tu reseña aquí...',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _enviarResena,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Enviar Reseña'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Lista de reseñas
          Expanded(
            child: resenasAsync.when(
              data: (resenas) {
                if (resenas.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No hay reseñas aún',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        Text(
                          'Sé el primero en dejar una reseña',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: resenas.length,
                  itemBuilder: (context, index) {
                    final resena = resenas[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.blue[100],
                                  child: Text(
                                    resena.nombreUsuario[0].toUpperCase(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueAccent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            resena.nombreUsuario,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          if (resena.esVerificada) ...[
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.verified,
                                              size: 16,
                                              color: Colors.green,
                                            ),
                                          ],
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          _buildStarRating(resena.calificacion.toDouble()),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${resena.fecha.day}/${resena.fecha.month}/${resena.fecha.year}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (currentUser?.uid == resena.usuarioId)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    color: Colors.red,
                                    onPressed: () => _eliminarResena(resena.id),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              resena.comentario,
                              style: const TextStyle(fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text('Error al cargar reseñas: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _enviarResena() async {
    final comentario = _comentarioController.text.trim();
    if (comentario.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe un comentario')),
      );
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    // Verificar si el usuario ya escribió una reseña
    final yaReseno = await ref
        .read(resenaNotifierProvider.notifier)
        .verificarUsuarioYaReseno(widget.producto.id, currentUser.uid);

    if (yaReseno) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ya has escrito una reseña para este producto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Obtener el nombre del usuario desde el perfil o usar el email
    final nombreUsuario = currentUser.email?.split('@')[0] ?? 'Usuario';

    final nuevaResena = Resena(
      id: '',
      productoId: widget.producto.id,
      usuarioId: currentUser.uid,
      nombreUsuario: nombreUsuario,
      comentario: comentario,
      calificacion: _calificacionSeleccionada,
      fecha: DateTime.now(),
    );

    await ref.read(resenaNotifierProvider.notifier).agregarResena(nuevaResena);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Reseña enviada con éxito!'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        _escribiendoResena = false;
        _comentarioController.clear();
        _calificacionSeleccionada = 5;
      });
      ref.refresh(resenasPorProductoProvider(widget.producto.id));
      ref.refresh(estadisticasProductoProvider(widget.producto.id));
    }
  }

  Future<void> _eliminarResena(String resenaId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Reseña'),
        content: const Text('¿Estás seguro de eliminar tu reseña?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await ref.read(resenaNotifierProvider.notifier).eliminarResena(resenaId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reseña eliminada'),
            backgroundColor: Colors.red,
          ),
        );
        ref.refresh(resenasPorProductoProvider(widget.producto.id));
        ref.refresh(estadisticasProductoProvider(widget.producto.id));
      }
    }
  }
}
