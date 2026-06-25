import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/centro_salud_provider.dart';

class RegistroCitaScreen extends StatefulWidget {
  const RegistroCitaScreen({super.key});

  @override
  State<RegistroCitaScreen> createState() => _RegistroCitaScreenState();
}

class _RegistroCitaScreenState extends State<RegistroCitaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _horaController = TextEditingController();

  int? _especialidadId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CentroSaludProvider>().cargarEspecialidades();
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _horaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar cita')),
      body: Consumer<CentroSaludProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.especialidades.isEmpty) {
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
                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del paciente',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingrese el nombre del paciente.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      key: ValueKey(_especialidadId),
                      initialValue: _especialidadId,
                      decoration: const InputDecoration(
                        labelText: 'Especialidad',
                        border: OutlineInputBorder(),
                      ),
                      items: provider.especialidades.map((especialidad) {
                        return DropdownMenuItem<int>(
                          value: especialidad.id,
                          child: Text(
                            '${especialidad.nombre} (${especialidad.citasDisponibles} cupos)',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _especialidadId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Seleccione una especialidad.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _horaController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Hora de atención',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      onTap: _seleccionarHora,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Seleccione la hora de atención.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: provider.isLoading ? null : _registrar,
                      icon: const Icon(Icons.check),
                      label: const Text('Registrar'),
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

  Future<void> _seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (hora == null || !mounted) {
      return;
    }

    _horaController.text = hora.format(context);
  }

  Future<void> _registrar() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final especialidadId = _especialidadId;
    if (especialidadId == null) {
      return;
    }

    try {
      final registrada = await context
          .read<CentroSaludProvider>()
          .registrarCita(
            nombrePaciente: _nombreController.text.trim(),
            especialidadId: especialidadId,
            hora: _horaController.text.trim(),
          );

      if (!mounted) {
        return;
      }

      if (!registrada) {
        _showSnackBar('Ya no existen cupos disponibles.');
        return;
      }

      _formKey.currentState?.reset();
      _nombreController.clear();
      _horaController.clear();
      setState(() {
        _especialidadId = null;
      });
      _showSnackBar('Cita registrada correctamente.');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('No se pudo registrar la cita.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
