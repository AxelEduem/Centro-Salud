class Especialidad {
  const Especialidad({
    this.id,
    required this.nombre,
    required this.citasDisponibles,
  });

  final int? id;
  final String nombre;
  final int citasDisponibles;

  Especialidad copyWith({int? id, String? nombre, int? citasDisponibles}) {
    return Especialidad(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      citasDisponibles: citasDisponibles ?? this.citasDisponibles,
    );
  }

  factory Especialidad.fromMap(Map<String, Object?> map) {
    return Especialidad(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      citasDisponibles: map['citasDisponibles'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'citasDisponibles': citasDisponibles,
    };
  }
}
