import 'package:flutter_test/flutter_test.dart';
import 'package:cotopaxi_rescue/main.dart';
import 'package:cotopaxi_rescue/domain/repositories/position_tracking_repository.dart';
import 'package:cotopaxi_rescue/domain/use_cases/start_position_sending.dart';
import 'package:cotopaxi_rescue/domain/use_cases/stop_position_sending.dart';

void main() {
  late _TrackingRepository trackingRepository;

  setUp(() {
    trackingRepository = _TrackingRepository();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      CotopaxiRescueApp(
        startPositionSending: StartPositionSending(trackingRepository),
        stopPositionSending: StopPositionSending(trackingRepository),
      ),
    );
  }

  testWidgets('permite entrar y salir como andinista', (tester) async {
    await pumpApp(tester);

    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(find.text('Entrar como rescatista'), findsOneWidget);

    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();

    expect(find.text('Pantalla de Andinista'), findsOneWidget);
    expect(trackingRepository.startCalls, 1);

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(trackingRepository.stopCalls, 1);
  });

  testWidgets('permite entrar y salir como rescatista', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.text('Pantalla de Rescatista'), findsOneWidget);
    expect(trackingRepository.startCalls, 1);

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como rescatista'), findsOneWidget);
    expect(trackingRepository.stopCalls, 1);
  });
}

class _TrackingRepository implements PositionTrackingRepository {
  int startCalls = 0;
  int stopCalls = 0;

  @override
  Future<void> startSendingPositions() async {
    startCalls++;
  }

  @override
  Future<void> stopSendingPositions() async {
    stopCalls++;
  }
}
