import 'package:flutter_test/flutter_test.dart';

import 'package:centro_salud/main.dart';

void main() {
  testWidgets('home screen shows main actions', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Centro de Salud'), findsOneWidget);
    expect(find.text('Registrar disponibilidad'), findsOneWidget);
    expect(find.text('Registrar cita'), findsOneWidget);
    expect(find.text('Atender cita'), findsOneWidget);
    expect(find.text('Reportes'), findsOneWidget);
  });
}
