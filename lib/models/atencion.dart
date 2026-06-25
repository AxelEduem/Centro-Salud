class Atencion {
  const Atencion({
    this.id,
    required this.citaId,
    required this.nombreDoctor,
    required this.sintomas,
    required this.diagnostico,
  });

  final int? id;
  final int citaId;
  final String nombreDoctor;
  final String sintomas;
  final String diagnostico;

  Atencion copyWith({
    int? id,
    int? citaId,
    String? nombreDoctor,
    String? sintomas,
    String? diagnostico,
  }) {
    return Atencion(
      id: id ?? this.id,
      citaId: citaId ?? this.citaId,
      nombreDoctor: nombreDoctor ?? this.nombreDoctor,
      sintomas: sintomas ?? this.sintomas,
      diagnostico: diagnostico ?? this.diagnostico,
    );
  }

  factory Atencion.fromMap(Map<String, Object?> map) {
    return Atencion(
      id: map['id'] as int?,
      citaId: map['citaId'] as int,
      nombreDoctor: map['nombreDoctor'] as String,
      sintomas: map['sintomas'] as String,
      diagnostico: map['diagnostico'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'citaId': citaId,
      'nombreDoctor': nombreDoctor,
      'sintomas': sintomas,
      'diagnostico': diagnostico,
    };
  }
}
