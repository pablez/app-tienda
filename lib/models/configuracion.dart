class ConfiguracionApp {
  final String tema;
  final String idioma;
  final bool notificacionesPush;
  final bool notificacionesEmail;
  final bool modoOscuro;
  final String monedaPrincipal;
  final bool mostrarPrecios;
  final int tiempoSesion; // en minutos
  final bool guardarDatos;
  final bool usarUbicacion;
  final String versionApp;
  final DateTime ultimaActualizacion;

  ConfiguracionApp({
    this.tema = 'default',
    this.idioma = 'es',
    this.notificacionesPush = true,
    this.notificacionesEmail = false,
    this.modoOscuro = false,
    this.monedaPrincipal = 'BOB',
    this.mostrarPrecios = true,
    this.tiempoSesion = 60,
    this.guardarDatos = true,
    this.usarUbicacion = false,
    this.versionApp = '1.0.0',
    required this.ultimaActualizacion,
  });

  factory ConfiguracionApp.fromJson(Map<String, dynamic> json) {
    return ConfiguracionApp(
      tema: json['tema'] ?? 'default',
      idioma: json['idioma'] ?? 'es',
      notificacionesPush: json['notificacionesPush'] ?? true,
      notificacionesEmail: json['notificacionesEmail'] ?? false,
      modoOscuro: json['modoOscuro'] ?? false,
      monedaPrincipal: json['monedaPrincipal'] ?? 'BOB',
      mostrarPrecios: json['mostrarPrecios'] ?? true,
      tiempoSesion: json['tiempoSesion'] ?? 60,
      guardarDatos: json['guardarDatos'] ?? true,
      usarUbicacion: json['usarUbicacion'] ?? false,
      versionApp: json['versionApp'] ?? '1.0.0',
      ultimaActualizacion: json['ultimaActualizacion'] != null
          ? DateTime.parse(json['ultimaActualizacion'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tema': tema,
      'idioma': idioma,
      'notificacionesPush': notificacionesPush,
      'notificacionesEmail': notificacionesEmail,
      'modoOscuro': modoOscuro,
      'monedaPrincipal': monedaPrincipal,
      'mostrarPrecios': mostrarPrecios,
      'tiempoSesion': tiempoSesion,
      'guardarDatos': guardarDatos,
      'usarUbicacion': usarUbicacion,
      'versionApp': versionApp,
      'ultimaActualizacion': ultimaActualizacion.toIso8601String(),
    };
  }

  ConfiguracionApp copyWith({
    String? tema,
    String? idioma,
    bool? notificacionesPush,
    bool? notificacionesEmail,
    bool? modoOscuro,
    String? monedaPrincipal,
    bool? mostrarPrecios,
    int? tiempoSesion,
    bool? guardarDatos,
    bool? usarUbicacion,
    String? versionApp,
    DateTime? ultimaActualizacion,
  }) {
    return ConfiguracionApp(
      tema: tema ?? this.tema,
      idioma: idioma ?? this.idioma,
      notificacionesPush: notificacionesPush ?? this.notificacionesPush,
      notificacionesEmail: notificacionesEmail ?? this.notificacionesEmail,
      modoOscuro: modoOscuro ?? this.modoOscuro,
      monedaPrincipal: monedaPrincipal ?? this.monedaPrincipal,
      mostrarPrecios: mostrarPrecios ?? this.mostrarPrecios,
      tiempoSesion: tiempoSesion ?? this.tiempoSesion,
      guardarDatos: guardarDatos ?? this.guardarDatos,
      usarUbicacion: usarUbicacion ?? this.usarUbicacion,
      versionApp: versionApp ?? this.versionApp,
      ultimaActualizacion: ultimaActualizacion ?? DateTime.now(),
    );
  }

  static ConfiguracionApp porDefecto() {
    return ConfiguracionApp(
      ultimaActualizacion: DateTime.now(),
    );
  }
}
