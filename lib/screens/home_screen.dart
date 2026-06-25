import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/home_option_card.dart';
import 'atencion_screen.dart';
import 'disponibilidad_screen.dart';
import 'registro_cita_screen.dart';
import 'reporte_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('dd/MM/yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Centro de Salud')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Registro diario de atenciones',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Fecha: $fecha', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            HomeOptionCard(
              icon: Icons.event_available,
              title: 'Registrar disponibilidad',
              subtitle: 'Definir cupos por especialidad.',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const DisponibilidadScreen(),
                ),
              ),
            ),
            HomeOptionCard(
              icon: Icons.person_add_alt_1,
              title: 'Registrar cita',
              subtitle: 'Crear una cita médica del día.',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const RegistroCitaScreen(),
                ),
              ),
            ),
            HomeOptionCard(
              icon: Icons.medical_services,
              title: 'Atender cita',
              subtitle: 'Registrar síntomas y diagnóstico.',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AtencionScreen()),
              ),
            ),
            HomeOptionCard(
              icon: Icons.summarize,
              title: 'Reportes',
              subtitle: 'Consultar citas por especialidad.',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const ReporteScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
