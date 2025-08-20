import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/configuracion.dart';

class ConfiguracionNotifier extends StateNotifier<ConfiguracionApp> {
  ConfiguracionNotifier() : super(ConfiguracionApp.porDefecto()) {
    cargarConfiguracion();
  }

  static const String _keyConfiguracion = 'configuracion_app';

  // Cargar configuración desde SharedPreferences
  Future<void> cargarConfiguracion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configString = prefs.getString(_keyConfiguracion);
      
      if (configString != null) {
        // En una implementación real, usarías json.decode
        // Por ahora mantenemos la configuración por defecto
        state = ConfiguracionApp.porDefecto();
      }
    } catch (e) {
      print('Error cargando configuración: $e');
      state = ConfiguracionApp.porDefecto();
    }
  }

  // Guardar configuración
  Future<void> guardarConfiguracion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // En una implementación real, usarías json.encode(state.toJson())
      await prefs.setString(_keyConfiguracion, 'configuracion_guardada');
    } catch (e) {
      print('Error guardando configuración: $e');
    }
  }

  // Cambiar tema
  void cambiarTema(String nuevoTema) {
    state = state.copyWith(tema: nuevoTema);
    guardarConfiguracion();
  }

  // Cambiar modo oscuro
  void cambiarModoOscuro(bool modoOscuro) {
    state = state.copyWith(modoOscuro: modoOscuro);
    guardarConfiguracion();
  }

  // Cambiar idioma
  void cambiarIdioma(String nuevoIdioma) {
    state = state.copyWith(idioma: nuevoIdioma);
    guardarConfiguracion();
  }

  // Cambiar notificaciones push
  void cambiarNotificacionesPush(bool activar) {
    state = state.copyWith(notificacionesPush: activar);
    guardarConfiguracion();
  }

  // Cambiar notificaciones email
  void cambiarNotificacionesEmail(bool activar) {
    state = state.copyWith(notificacionesEmail: activar);
    guardarConfiguracion();
  }

  // Cambiar moneda principal
  void cambiarMonedaPrincipal(String nuevaMoneda) {
    state = state.copyWith(monedaPrincipal: nuevaMoneda);
    guardarConfiguracion();
  }

  // Cambiar mostrar precios
  void cambiarMostrarPrecios(bool mostrar) {
    state = state.copyWith(mostrarPrecios: mostrar);
    guardarConfiguracion();
  }

  // Cambiar tiempo de sesión
  void cambiarTiempoSesion(int minutos) {
    state = state.copyWith(tiempoSesion: minutos);
    guardarConfiguracion();
  }

  // Cambiar guardar datos
  void cambiarGuardarDatos(bool guardar) {
    state = state.copyWith(guardarDatos: guardar);
    guardarConfiguracion();
  }

  // Cambiar usar ubicación
  void cambiarUsarUbicacion(bool usar) {
    state = state.copyWith(usarUbicacion: usar);
    guardarConfiguracion();
  }

  // Restablecer configuración por defecto
  void restablecerPorDefecto() {
    state = ConfiguracionApp.porDefecto();
    guardarConfiguracion();
  }

  // Actualizar configuración completa
  void actualizarConfiguracion(ConfiguracionApp nuevaConfig) {
    state = nuevaConfig;
    guardarConfiguracion();
  }
}

// Provider principal
final configuracionProvider = StateNotifierProvider<ConfiguracionNotifier, ConfiguracionApp>((ref) {
  return ConfiguracionNotifier();
});

// Providers específicos para cada configuración
final modoOscuroProvider = Provider<bool>((ref) {
  return ref.watch(configuracionProvider).modoOscuro;
});

final idiomaProvider = Provider<String>((ref) {
  return ref.watch(configuracionProvider).idioma;
});

final notificacionesPushProvider = Provider<bool>((ref) {
  return ref.watch(configuracionProvider).notificacionesPush;
});

final monedaPrincipalProvider = Provider<String>((ref) {
  return ref.watch(configuracionProvider).monedaPrincipal;
});

final mostrarPreciosProvider = Provider<bool>((ref) {
  return ref.watch(configuracionProvider).mostrarPrecios;
});
