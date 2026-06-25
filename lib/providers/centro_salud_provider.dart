import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/atencion.dart';
import '../models/cita.dart';
import '../models/especialidad.dart';

class CentroSaludProvider extends ChangeNotifier {
  CentroSaludProvider({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  final List<Especialidad> _especialidades = [];
  final List<Cita> _citasRegistradas = [];
  final List<Cita> _citasReporte = [];

  bool _isLoading = false;

  List<Especialidad> get especialidades => List.unmodifiable(_especialidades);
  List<Cita> get citasRegistradas => List.unmodifiable(_citasRegistradas);
  List<Cita> get citasReporte => List.unmodifiable(_citasReporte);
  bool get isLoading => _isLoading;

  Future<void> cargarEspecialidades() async {
    await _runLoadingTask(() async {
      final especialidades = await _databaseHelper.getEspecialidades();
      _especialidades
        ..clear()
        ..addAll(especialidades);
    });
  }

  Future<void> registrarDisponibilidad(Map<int, int> disponibilidades) async {
    await _runLoadingTask(() async {
      for (final entry in disponibilidades.entries) {
        await _databaseHelper.updateDisponibilidad(entry.key, entry.value);
      }
      final especialidades = await _databaseHelper.getEspecialidades();
      _especialidades
        ..clear()
        ..addAll(especialidades);
    });
  }

  Future<bool> registrarCita({
    required String nombrePaciente,
    required int especialidadId,
    required String hora,
  }) async {
    var registrada = false;

    await _runLoadingTask(() async {
      registrada = await _databaseHelper.registrarCita(
        Cita(
          nombrePaciente: nombrePaciente,
          especialidadId: especialidadId,
          hora: hora,
          estado: CitaEstado.registrada,
        ),
      );
      final especialidades = await _databaseHelper.getEspecialidades();
      _especialidades
        ..clear()
        ..addAll(especialidades);
    });

    return registrada;
  }

  Future<void> cargarCitasRegistradas() async {
    await _runLoadingTask(() async {
      final citas = await _databaseHelper.getCitasByEstado(
        CitaEstado.registrada,
      );
      _citasRegistradas
        ..clear()
        ..addAll(citas);
    });
  }

  Future<void> registrarAtencion({
    required int citaId,
    required String nombreDoctor,
    required String sintomas,
    required String diagnostico,
  }) async {
    await _runLoadingTask(() async {
      await _databaseHelper.registrarAtencion(
        Atencion(
          citaId: citaId,
          nombreDoctor: nombreDoctor,
          sintomas: sintomas,
          diagnostico: diagnostico,
        ),
      );
      final citas = await _databaseHelper.getCitasByEstado(
        CitaEstado.registrada,
      );
      _citasRegistradas
        ..clear()
        ..addAll(citas);
    });
  }

  Future<void> cancelarCita(int citaId) async {
    await _runLoadingTask(() async {
      await _databaseHelper.cancelarCita(citaId);

      final citas = await _databaseHelper.getCitasByEstado(
        CitaEstado.registrada,
      );

      _citasRegistradas
        ..clear()
        ..addAll(citas);
    });
  }

  Future<void> cargarCitasPorEspecialidad(int especialidadId) async {
    await _runLoadingTask(() async {
      final citas = await _databaseHelper.getCitasByEspecialidad(
        especialidadId,
      );
      _citasReporte
        ..clear()
        ..addAll(citas);
    });
  }

  void limpiarReporte() {
    _citasReporte.clear();
    notifyListeners();
  }

  Future<void> _runLoadingTask(Future<void> Function() task) async {
    _isLoading = true;
    notifyListeners();

    try {
      await task();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
