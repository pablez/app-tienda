import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pedido.dart';

class HistorialPedidosScreen extends StatelessWidget {
  const HistorialPedidosScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color estadoColor(String estado) {
      switch (estado.toLowerCase()) {
        case 'entregado':
          return Colors.greenAccent.shade100;
        case 'pendiente':
          return Colors.orange.shade100;
        case 'cancelado':
          return Colors.red.shade100;
        default:
          return Colors.grey.shade200;
      }
    }
    Color estadoTextColor(String estado) {
      switch (estado.toLowerCase()) {
        case 'entregado':
          return Colors.green.shade700;
        case 'pendiente':
          return Colors.orange.shade700;
        case 'cancelado':
          return Colors.red.shade700;
        default:
          return Colors.grey.shade700;
      }
    }
    String formatearFecha(DateTime fecha) {
      return "${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}";
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Historial de Pedidos', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('pedidos').orderBy('fecha', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar los pedidos.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final pedidos = snapshot.data!.docs.map((doc) => Pedido.fromFirestore(doc)).toList();
          if (pedidos.isEmpty) {
            return const Center(child: Text('No tienes pedidos realizados.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: pedidos.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final pedido = pedidos[index];
              return Card(
                color: estadoColor(pedido.estado),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ExpansionTile(
                  title: Row(
                    children: [
                      Icon(Icons.receipt_long, color: Colors.blueAccent),
                      const SizedBox(width: 8),
                      Text(
                        'Pedido #${pedido.id.substring(0, 5)}...',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  subtitle: Row(
                    children: [
                      Text(
                        'Estado: ',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      Text(
                        pedido.estado,
                        style: TextStyle(
                          color: estadoTextColor(pedido.estado),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.calendar_today, size: 16, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Text(
                        formatearFecha(pedido.fecha),
                        style: const TextStyle(color: Colors.blueGrey),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Productos:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          ...pedido.productos.map((item) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blueAccent.withOpacity(0.1)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['nombre'] ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  Text('Cantidad: ${item['cantidad']}', style: const TextStyle(color: Colors.black54)),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}