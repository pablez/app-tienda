import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/configuracion_provider.dart';

class ConfiguracionScreen extends ConsumerWidget {
  const ConfiguracionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuracion = ref.watch(configuracionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSeccionApariencia(context, ref, configuracion),
            const SizedBox(height: 24),
            _buildSeccionNotificaciones(context, ref, configuracion),
            const SizedBox(height: 24),
            _buildSeccionPrivacidad(context, ref, configuracion),
            const SizedBox(height: 24),
            _buildSeccionApp(context, ref, configuracion),
            const SizedBox(height: 24),
            _buildSeccionAcciones(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionApariencia(BuildContext context, WidgetRef ref, configuracion) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Apariencia',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Tema Oscuro'),
              subtitle: const Text('Activar modo oscuro'),
              value: configuracion.modoOscuro,
              onChanged: (value) {
                ref.read(configuracionProvider.notifier).cambiarModoOscuro(value);
              },
            ),
            ListTile(
              title: const Text('Idioma'),
              subtitle: Text(_getIdiomaTexto(configuracion.idioma)),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _mostrarSelectorIdioma(context, ref, configuracion.idioma),
            ),
            ListTile(
              title: const Text('Moneda'),
              subtitle: Text(_getMonedaTexto(configuracion.monedaPrincipal)),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _mostrarSelectorMoneda(context, ref, configuracion.monedaPrincipal),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionNotificaciones(BuildContext context, WidgetRef ref, configuracion) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Notificaciones',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Notificaciones Push'),
              subtitle: const Text('Recibir notificaciones del sistema'),
              value: configuracion.notificacionesPush,
              onChanged: (value) {
                ref.read(configuracionProvider.notifier).cambiarNotificacionesPush(value);
              },
            ),
            SwitchListTile(
              title: const Text('Ofertas y Promociones'),
              subtitle: const Text('Notificaciones de descuentos'),
              value: configuracion.notificacionesEmail,
              onChanged: (value) {
                ref.read(configuracionProvider.notifier).cambiarNotificacionesEmail(value);
              },
            ),
            SwitchListTile(
              title: const Text('Actualización de Pedidos'),
              subtitle: const Text('Estado de tus pedidos'),
              value: configuracion.mostrarPrecios,
              onChanged: (value) {
                ref.read(configuracionProvider.notifier).cambiarMostrarPrecios(value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionPrivacidad(BuildContext context, WidgetRef ref, configuracion) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.security, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Privacidad y Seguridad',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Análisis de Uso'),
              subtitle: const Text('Ayudar a mejorar la app'),
              value: configuracion.guardarDatos,
              onChanged: (value) {
                ref.read(configuracionProvider.notifier).cambiarGuardarDatos(value);
              },
            ),
            SwitchListTile(
              title: const Text('Compartir Datos'),
              subtitle: const Text('Compartir con terceros'),
              value: configuracion.usarUbicacion,
              onChanged: (value) {
                ref.read(configuracionProvider.notifier).cambiarUsarUbicacion(value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionApp(BuildContext context, WidgetRef ref, configuracion) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Información de la App',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Versión'),
              subtitle: const Text('1.0.0'),
              trailing: const Icon(Icons.info),
            ),
            ListTile(
              title: const Text('Última Actualización'),
              subtitle: const Text('Diciembre 2024'),
              trailing: const Icon(Icons.update),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionAcciones(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Acciones',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Exportar Configuración'),
              subtitle: const Text('Guardar configuración actual'),
              leading: const Icon(Icons.file_download),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _exportarConfiguracion(context),
            ),
            ListTile(
              title: const Text('Importar Configuración'),
              subtitle: const Text('Restaurar desde archivo'),
              leading: const Icon(Icons.file_upload),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _importarConfiguracion(context),
            ),
            const Divider(),
            ListTile(
              title: const Text(
                'Restablecer Configuración',
                style: TextStyle(color: Colors.red),
              ),
              subtitle: const Text('Volver a valores por defecto'),
              leading: const Icon(Icons.restore, color: Colors.red),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
              onTap: () => _mostrarDialogoReset(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarSelectorIdioma(BuildContext context, WidgetRef ref, String idiomaActual) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Idioma'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOpcionIdioma(context, ref, 'es', 'Español', idiomaActual),
            _buildOpcionIdioma(context, ref, 'en', 'English', idiomaActual),
            _buildOpcionIdioma(context, ref, 'pt', 'Português', idiomaActual),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcionIdioma(BuildContext context, WidgetRef ref, String codigo, String nombre, String actual) {
    return RadioListTile<String>(
      title: Text(nombre),
      value: codigo,
      groupValue: actual,
      onChanged: (value) {
        if (value != null) {
          ref.read(configuracionProvider.notifier).cambiarIdioma(value);
          Navigator.of(context).pop();
        }
      },
    );
  }

  void _mostrarSelectorMoneda(BuildContext context, WidgetRef ref, String monedaActual) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Moneda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOpcionMoneda(context, ref, 'BOB', 'Bolivianos (Bs.)', monedaActual),
            _buildOpcionMoneda(context, ref, 'USD', 'Dólares (\$)', monedaActual),
            _buildOpcionMoneda(context, ref, 'EUR', 'Euros (€)', monedaActual),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcionMoneda(BuildContext context, WidgetRef ref, String codigo, String nombre, String actual) {
    return RadioListTile<String>(
      title: Text(nombre),
      value: codigo,
      groupValue: actual,
      onChanged: (value) {
        if (value != null) {
          ref.read(configuracionProvider.notifier).cambiarMonedaPrincipal(value);
          Navigator.of(context).pop();
        }
      },
    );
  }

  void _mostrarDialogoReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restablecer Configuración'),
        content: const Text(
          '¿Estás seguro de que quieres restablecer toda la configuración a los valores por defecto?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(configuracionProvider.notifier).restablecerPorDefecto();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Configuración restablecida')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
  }

  void _exportarConfiguracion(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Función de exportación en desarrollo')),
    );
  }

  void _importarConfiguracion(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Función de importación en desarrollo')),
    );
  }

  String _getIdiomaTexto(String codigo) {
    switch (codigo) {
      case 'es':
        return 'Español';
      case 'en':
        return 'English';
      case 'pt':
        return 'Português';
      default:
        return codigo.toUpperCase();
    }
  }

  String _getMonedaTexto(String codigo) {
    switch (codigo) {
      case 'BOB':
        return 'Bolivianos (Bs.)';
      case 'USD':
        return 'Dólares (\$)';
      case 'EUR':
        return 'Euros (€)';
      default:
        return codigo;
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }
}