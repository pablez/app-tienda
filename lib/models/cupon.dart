class Cupon {
  final String id;
  final String codigo;
  final String nombre;
  final String descripcion;
  final TipoCupon tipo;
  final double valor; // Porcentaje o monto fijo
  final double montoMinimo;
  final int usosMaximos;
  final int usosActuales;
  final DateTime fechaInicio;
  final DateTime fechaExpiracion;
  final bool activo;
  final List<String> categoriasPermitidas;
  final List<String> productosPermitidos;

  Cupon({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.descripcion,
    required this.tipo,
    required this.valor,
    this.montoMinimo = 0.0,
    this.usosMaximos = -1, // -1 = ilimitado
    this.usosActuales = 0,
    required this.fechaInicio,
    required this.fechaExpiracion,
    this.activo = true,
    this.categoriasPermitidas = const [],
    this.productosPermitidos = const [],
  });

  factory Cupon.fromJson(Map<String, dynamic> json) {
    return Cupon(
      id: json['id'] ?? '',
      codigo: json['codigo'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      tipo: TipoCupon.values.firstWhere(
        (e) => e.toString().split('.').last == json['tipo'],
        orElse: () => TipoCupon.porcentaje,
      ),
      valor: (json['valor'] ?? 0.0).toDouble(),
      montoMinimo: (json['montoMinimo'] ?? 0.0).toDouble(),
      usosMaximos: json['usosMaximos'] ?? -1,
      usosActuales: json['usosActuales'] ?? 0,
      fechaInicio: DateTime.parse(json['fechaInicio']),
      fechaExpiracion: DateTime.parse(json['fechaExpiracion']),
      activo: json['activo'] ?? true,
      categoriasPermitidas: List<String>.from(json['categoriasPermitidas'] ?? []),
      productosPermitidos: List<String>.from(json['productosPermitidos'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigo': codigo,
      'nombre': nombre,
      'descripcion': descripcion,
      'tipo': tipo.toString().split('.').last,
      'valor': valor,
      'montoMinimo': montoMinimo,
      'usosMaximos': usosMaximos,
      'usosActuales': usosActuales,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaExpiracion': fechaExpiracion.toIso8601String(),
      'activo': activo,
      'categoriasPermitidas': categoriasPermitidas,
      'productosPermitidos': productosPermitidos,
    };
  }

  bool get esValido {
    final ahora = DateTime.now();
    return activo &&
           ahora.isAfter(fechaInicio) &&
           ahora.isBefore(fechaExpiracion) &&
           (usosMaximos == -1 || usosActuales < usosMaximos);
  }

  bool puedeAplicarseA(double subtotal, List<String> categoriasCarrito, List<String> productosCarrito) {
    // Verificar monto mínimo
    if (subtotal < montoMinimo) return false;

    // Verificar categorías permitidas
    if (categoriasPermitidas.isNotEmpty) {
      bool tieneCategoriaPermitida = categoriasCarrito.any((cat) => categoriasPermitidas.contains(cat));
      if (!tieneCategoriaPermitida) return false;
    }

    // Verificar productos permitidos
    if (productosPermitidos.isNotEmpty) {
      bool tieneProductoPermitido = productosCarrito.any((prod) => productosPermitidos.contains(prod));
      if (!tieneProductoPermitido) return false;
    }

    return true;
  }

  double calcularDescuento(double subtotal) {
    switch (tipo) {
      case TipoCupon.porcentaje:
        return subtotal * (valor / 100);
      case TipoCupon.montoFijo:
        return valor;
      case TipoCupon.envioGratis:
        return 0.0; // El descuento de envío se maneja por separado
    }
  }
}

enum TipoCupon {
  porcentaje,
  montoFijo,
  envioGratis,
}
