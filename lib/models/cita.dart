class CitaEstado {
  static const registrada = 'Registrada';
  static const atendida = 'Atendida';
  static const anulada = 'Anulada';

  static const valores = [registrada, atendida, anulada];
}

class Cita {
  const Cita({
    this.id,
    required this.nombrePaciente,
    required this.especialidadId,
    required this.hora,
    required this.estado,
    this.especialidadNombre,
  });

  final int? id;
  final String nombrePaciente;
  final int especialidadId;
  final String hora;
  final String estado;
  final String? especialidadNombre;

  Cita copyWith({
    int? id,
    String? nombrePaciente,
    int? especialidadId,
    String? hora,
    String? estado,
    String? especialidadNombre,
  }) {
    return Cita(
      id: id ?? this.id,
      nombrePaciente: nombrePaciente ?? this.nombrePaciente,
      especialidadId: especialidadId ?? this.especialidadId,
      hora: hora ?? this.hora,
      estado: estado ?? this.estado,
      especialidadNombre: especialidadNombre ?? this.especialidadNombre,
    );
  }

  factory Cita.fromMap(Map<String, Object?> map) {
    return Cita(
      id: map['id'] as int?,
      nombrePaciente: map['nombrePaciente'] as String,
      especialidadId: map['especialidadId'] as int,
      hora: map['hora'] as String,
      estado: map['estado'] as String,
      especialidadNombre: map['especialidadNombre'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'nombrePaciente': nombrePaciente,
      'especialidadId': especialidadId,
      'hora': hora,
      'estado': estado,
    };
  }
}
