class UserProfile {
  final String id;
  final String nombre;
  final String apellido;
  final String email;
  final String? telefono;
  final String? direccion;
  final String? ciudad;
  final DateTime fechaRegistro;

  UserProfile({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    this.telefono,
    this.direccion,
    this.ciudad,
    required this.fechaRegistro,
  });

  factory UserProfile.fromMap(String id, Map<String, dynamic> data) {
    return UserProfile(
      id: id,
      nombre: data['nombre'] ?? '',
      apellido: data['apellido'] ?? '',
      email: data['email'] ?? '',
      telefono: data['telefono'],
      direccion: data['direccion'],
      ciudad: data['ciudad'],
      fechaRegistro: data['fechaRegistro']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'direccion': direccion,
      'ciudad': ciudad,
      'fechaRegistro': fechaRegistro,
    };
  }

  UserProfile copyWith({
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    String? direccion,
    String? ciudad,
  }) {
    return UserProfile(
      id: id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
      fechaRegistro: fechaRegistro,
    );
  }
}
