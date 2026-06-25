import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cita.dart';
import '../providers/centro_salud_provider.dart';

class ReporteScreen extends StatefulWidget {
  const ReporteScreen({super.key});

  @override
  State<ReporteScreen> createState() => _ReporteScreenState();
}

class _ReporteScreenState extends State<ReporteScreen> {
  int? _especialidadId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<CentroSaludProvider>();
      provider.cargarEspecialidades();
      provider.limpiarReporte();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: Consumer<CentroSaludProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.especialidades.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(_especialidadId),
                    initialValue: _especialidadId,
                    decoration: const InputDecoration(
                      labelText: 'Especialidad',
                      border: OutlineInputBorder(),
                    ),
                    items: provider.especialidades.map((especialidad) {
                      return DropdownMenuItem<int>(
                        value: especialidad.id,
                        child: Text(especialidad.nombre),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _especialidadId = value;
                      });

                      if (value == null) {
                        provider.limpiarReporte();
                      } else {
                        provider.cargarCitasPorEspecialidad(value);
                      }
                    },
                  ),
                ),
                Expanded(child: _buildContent(provider)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(CentroSaludProvider provider) {
    if (_especialidadId == null) {
      return const Center(child: Text('Seleccione una especialidad.'));
    }

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.citasReporte.isEmpty) {
      return const Center(child: Text('No existen citas registradas.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: provider.citasReporte.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final cita = provider.citasReporte[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(cita.nombrePaciente),
            subtitle: Text('Hora: ${cita.hora}'),
            trailing: _EstadoChip(estado: cita.estado),
          ),
        );
      },
    );
  }
}

class _EstadoChip extends StatelessWidget {
  const _EstadoChip({required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final Color backgroundColor;
    final Color foregroundColor;

    switch (estado) {
      case CitaEstado.atendida:
        backgroundColor = colorScheme.primaryContainer;
        foregroundColor = colorScheme.onPrimaryContainer;
      case CitaEstado.anulada:
        backgroundColor = colorScheme.errorContainer;
        foregroundColor = colorScheme.onErrorContainer;
      default:
        backgroundColor = colorScheme.secondaryContainer;
        foregroundColor = colorScheme.onSecondaryContainer;
    }

    return Chip(
      label: Text(estado),
      backgroundColor: backgroundColor,
      labelStyle: TextStyle(color: foregroundColor),
    );
  }
}
