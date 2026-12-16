import 'package:flutter_test/flutter_test.dart';
import 'package:cotopaxi_rescue/main.dart';

void main() {
  testWidgets('muestra la confirmación de inicio y las capas', (tester) async {
    await tester.pumpWidget(const CotopaxiRescueApp());

    expect(find.text('Proyecto base listo'), findsOneWidget);
    expect(
      find.text('Arquitectura separada: domain · data · presentation'),
      findsOneWidget,
    );
  });
}
