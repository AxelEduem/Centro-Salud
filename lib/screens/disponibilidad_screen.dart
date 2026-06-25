import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/especialidad.dart';
import '../providers/centro_salud_provider.dart';

class DisponibilidadScreen extends StatefulWidget {
  const DisponibilidadScreen({super.key});

  @override
  State<DisponibilidadScreen> createState() => _DisponibilidadScreenState();
}

class _DisponibilidadScreenState extends State<DisponibilidadScreen> {
  final _controllers = <int, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CentroSaludProvider>().cargarEspecialidades();
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Disponibilidad')),
      body: Consumer<CentroSaludProvider>(
        builder: (context, provider, child) {
          _syncControllers(provider.especialidades);

          if (provider.isLoading && provider.especialidades.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.especialidades.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final especialidad = provider.especialidades[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  especialidad.nombre,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 110,
                                child: TextField(
                                  controller: _controllers[especialidad.id],
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Cupos',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: provider.isLoading ? null : _guardar,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _syncControllers(List<Especialidad> especialidades) {
    final idsActivos = <int>{};

    for (final especialidad in especialidades) {
      final id = especialidad.id;
      if (id == null) {
        continue;
      }

      idsActivos.add(id);
      _controllers.putIfAbsent(
        id,
        () => TextEditingController(
          text: especialidad.citasDisponibles.toString(),
        ),
      );
    }

    final idsParaRemover = _controllers.keys
        .where((id) => !idsActivos.contains(id))
        .toList(growable: false);
    for (final id in idsParaRemover) {
      _controllers.remove(id)?.dispose();
    }
  }

  Future<void> _guardar() async {
    final disponibilidades = <int, int>{};

    for (final entry in _controllers.entries) {
      final text = entry.value.text.trim();
      final cantidad = int.tryParse(text);
      if (text.isEmpty || cantidad == null || cantidad < 0) {
        _showSnackBar(
          'Ingrese una cantidad válida para todas las especialidades.',
        );
        return;
      }
      disponibilidades[entry.key] = cantidad;
    }

    try {
      await context.read<CentroSaludProvider>().registrarDisponibilidad(
        disponibilidades,
      );
      if (!mounted) {
        return;
      }
      _showSnackBar('Disponibilidad registrada correctamente.');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('No se pudo registrar la disponibilidad.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
