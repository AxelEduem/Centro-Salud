import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cita.dart';
import '../providers/centro_salud_provider.dart';
import '../widgets/read_only_field.dart';

class AtencionScreen extends StatefulWidget {
  const AtencionScreen({super.key});

  @override
  State<AtencionScreen> createState() => _AtencionScreenState();
}

class _AtencionScreenState extends State<AtencionScreen> {
  static const _sintomas = [
    'Dolor de cabeza',
    'Tos',
    'Fiebre',
    'Dolor abdominal',
    'Náuseas',
    'Dolor muscular',
  ];

  static const _diagnosticos = [
    'Resfrío',
    'Gripe',
    'Gastritis',
    'Migraña',
    'Hipertensión',
    'Alergia',
  ];

  final _formKey = GlobalKey<FormState>();
  final _doctorController = TextEditingController();

  int? _citaId;
  String? _sintoma;
  String? _diagnostico;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CentroSaludProvider>().cargarCitasRegistradas();
    });
  }

  @override
  void dispose() {
    _doctorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atención médica')),
      body: Consumer<CentroSaludProvider>(
        builder: (context, provider, child) {
          final citaSeleccionada = _buscarCita(provider.citasRegistradas);

          if (provider.isLoading && provider.citasRegistradas.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int>(
                      key: ValueKey(citaSeleccionada?.id),
                      initialValue: citaSeleccionada?.id,
                      decoration: const InputDecoration(
                        labelText: 'Cita registrada',
                        border: OutlineInputBorder(),
                      ),
                      items: provider.citasRegistradas.map((cita) {
                        return DropdownMenuItem<int>(
                          value: cita.id,
                          child: Text(
                            '${cita.nombrePaciente} - ${cita.especialidadNombre ?? ''} - ${cita.hora}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        _doctorController.clear();

                        setState(() {
                          _citaId = value;
                          _sintoma = null;
                          _diagnostico = null;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Seleccione una cita.';
                        }
                        return null;
                      },
                    ),
                    if (provider.citasRegistradas.isEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('No existen citas registradas pendientes.'),
                    ],
                    if (citaSeleccionada != null) ...[
                      const SizedBox(height: 16),
                      ReadOnlyField(
                        label: 'Nombre del paciente',
                        value: citaSeleccionada.nombrePaciente,
                      ),
                      const SizedBox(height: 16),
                      ReadOnlyField(
                        label: 'Especialidad',
                        value: citaSeleccionada.especialidadNombre ?? '',
                      ),
                      const SizedBox(height: 16),
                      ReadOnlyField(
                        label: 'Hora',
                        value: citaSeleccionada.hora,
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _doctorController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del doctor',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingrese el nombre del doctor.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: ValueKey(_sintoma),
                      initialValue: _sintoma,
                      decoration: const InputDecoration(
                        labelText: 'Síntomas',
                        border: OutlineInputBorder(),
                      ),
                      items: _sintomas
                          .map(
                            (sintoma) => DropdownMenuItem<String>(
                              value: sintoma,
                              child: Text(sintoma),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _sintoma = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Seleccione los síntomas.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: ValueKey(_diagnostico),
                      initialValue: _diagnostico,
                      decoration: const InputDecoration(
                        labelText: 'Diagnóstico',
                        border: OutlineInputBorder(),
                      ),
                      items: _diagnosticos
                          .map(
                            (diagnostico) => DropdownMenuItem<String>(
                              value: diagnostico,
                              child: Text(diagnostico),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _diagnostico = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Seleccione el diagnóstico.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: provider.isLoading ? null : _guardar,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar atención'),
                    ),

                    const SizedBox(height: 12),

                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: provider.isLoading || _citaId == null
                          ? null
                          : _cancelarCita,
                      icon: const Icon(Icons.cancel),
                      label: const Text('Cancelar cita'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Cita? _buscarCita(List<Cita> citas) {
    final citaId = _citaId;
    if (citaId == null) {
      return null;
    }

    for (final cita in citas) {
      if (cita.id == citaId) {
        return cita;
      }
    }
    return null;
  }

  Future<void> _guardar() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final citaId = _citaId;
    final sintoma = _sintoma;
    final diagnostico = _diagnostico;
    if (citaId == null || sintoma == null || diagnostico == null) {
      return;
    }

    try {
      await context.read<CentroSaludProvider>().registrarAtencion(
        citaId: citaId,
        nombreDoctor: _doctorController.text.trim(),
        sintomas: sintoma,
        diagnostico: diagnostico,
      );

      if (!mounted) {
        return;
      }

      _formKey.currentState?.reset();
      _doctorController.clear();
      setState(() {
        _citaId = null;
        _sintoma = null;
        _diagnostico = null;
      });
      _showSnackBar('La atención fue registrada.');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('No se pudo registrar la atención.');
    }
  }

  Future<void> _cancelarCita() async {
    final citaId = _citaId;

    if (citaId == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Cancelar cita'),
          content: const Text(
            '¿Está seguro de cancelar esta cita?\n\n'
            'Esta acción marcará la cita como Anulada.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sí, cancelar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    try {
      await context.read<CentroSaludProvider>().cancelarCita(citaId);

      if (!mounted) return;

      _formKey.currentState?.reset();
      _doctorController.clear();

      setState(() {
        _citaId = null;
        _sintoma = null;
        _diagnostico = null;
      });

      _showSnackBar('La cita fue anulada correctamente.');
    } catch (_) {
      if (!mounted) return;

      _showSnackBar('No se pudo cancelar la cita.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
