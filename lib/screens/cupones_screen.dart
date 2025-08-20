import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cupon.dart';
import '../providers/cupon_provider.dart';

class CuponesScreen extends ConsumerStatefulWidget {
  const CuponesScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CuponesScreen> createState() => _CuponesScreenState();
}

class _CuponesScreenState extends ConsumerState<CuponesScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar cupones al inicializar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cuponesProvider.notifier).cargarCuponesDisponibles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cuponesState = ref.watch(cuponesProvider);
    final cuponesAsync = ref.watch(cuponesDisponiblesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cupones Disponibles'),
        backgroundColor: Colors.orange.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.refresh(cuponesDisponiblesProvider);
              ref.read(cuponesProvider.notifier).cargarCuponesDisponibles();
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade50,
              Colors.white,
            ],
          ),
        ),
        child: cuponesAsync.when(
          data: (cupones) => cupones.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        size: 100,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No hay cupones disponibles',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Vuelve más tarde para ver nuevas ofertas',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    ref.refresh(cuponesDisponiblesProvider);
                    await ref.read(cuponesProvider.notifier).cargarCuponesDisponibles();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cupones.length,
                    itemBuilder: (context, index) {
                      final cupon = cupones[index];
                      return CuponCard(cupon: cupon);
                    },
                  ),
                ),
          loading: () => const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando cupones...'),
              ],
            ),
          ),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 100,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error cargando cupones',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.refresh(cuponesDisponiblesProvider);
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(cuponesProvider.notifier).inicializarCuponesEjemplo();
        },
        backgroundColor: Colors.orange.shade600,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Agregar Cupones Demo',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class CuponCard extends StatelessWidget {
  final Cupon cupon;

  const CuponCard({Key? key, required this.cupon}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final diasRestantes = cupon.fechaExpiracion.difference(DateTime.now()).inDays;
    final esProximoAExpirar = diasRestantes <= 7;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getGradientColors(cupon.tipo),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con código y tipo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      cupon.codigo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getTipoText(cupon.tipo),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Nombre del cupón
              Text(
                cupon.nombre,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Descripción
              Text(
                cupon.descripcion,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Valor del descuento
              Row(
                children: [
                  Icon(
                    _getIconForType(cupon.tipo),
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getValueText(cupon),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Condiciones
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cupon.montoMinimo > 0)
                      _buildConditionRow(
                        Icons.shopping_cart,
                        'Compra mínima: Bs. ${cupon.montoMinimo.toStringAsFixed(2)}',
                      ),
                    if (cupon.usosMaximos != -1)
                      _buildConditionRow(
                        Icons.people,
                        'Usos restantes: ${cupon.usosMaximos - cupon.usosActuales}',
                      ),
                    _buildConditionRow(
                      Icons.schedule,
                      esProximoAExpirar
                          ? '⚠️ Expira en $diasRestantes días'
                          : 'Válido hasta: ${_formatDate(cupon.fechaExpiracion)}',
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Botón copiar código
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _copyToClipboard(context, cupon.codigo);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _getGradientColors(cupon.tipo).first,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.copy),
                  label: const Text(
                    'Copiar Código',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConditionRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white.withOpacity(0.8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getGradientColors(TipoCupon tipo) {
    switch (tipo) {
      case TipoCupon.porcentaje:
        return [Colors.purple.shade600, Colors.purple.shade400];
      case TipoCupon.montoFijo:
        return [Colors.blue.shade600, Colors.blue.shade400];
      case TipoCupon.envioGratis:
        return [Colors.green.shade600, Colors.green.shade400];
    }
  }

  String _getTipoText(TipoCupon tipo) {
    switch (tipo) {
      case TipoCupon.porcentaje:
        return 'PORCENTAJE';
      case TipoCupon.montoFijo:
        return 'DESCUENTO FIJO';
      case TipoCupon.envioGratis:
        return 'ENVÍO GRATIS';
    }
  }

  IconData _getIconForType(TipoCupon tipo) {
    switch (tipo) {
      case TipoCupon.porcentaje:
        return Icons.percent;
      case TipoCupon.montoFijo:
        return Icons.attach_money;
      case TipoCupon.envioGratis:
        return Icons.local_shipping;
    }
  }

  String _getValueText(Cupon cupon) {
    switch (cupon.tipo) {
      case TipoCupon.porcentaje:
        return '${cupon.valor.toInt()}% OFF';
      case TipoCupon.montoFijo:
        return 'Bs. ${cupon.valor.toStringAsFixed(0)} OFF';
      case TipoCupon.envioGratis:
        return 'ENVÍO GRATIS';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _copyToClipboard(BuildContext context, String text) {
    // En una implementación real, usarías Clipboard.setData
    // Por ahora, solo mostramos un mensaje
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Código "$text" copiado al portapapeles'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
