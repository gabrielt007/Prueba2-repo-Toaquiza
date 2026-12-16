import 'dart:async';

import 'package:cotopaxi_rescue/domain/entities/acceleration_reading.dart';
import 'package:cotopaxi_rescue/domain/entities/chat_message.dart';
import 'package:cotopaxi_rescue/domain/entities/fall_event.dart';
import 'package:cotopaxi_rescue/domain/entities/geo_position.dart';
import 'package:cotopaxi_rescue/domain/entities/location_access_status.dart';
import 'package:cotopaxi_rescue/domain/entities/position_sending_error.dart';
import 'package:cotopaxi_rescue/domain/entities/rescue_user.dart';
import 'package:cotopaxi_rescue/domain/entities/weather_conditions.dart';
import 'package:cotopaxi_rescue/domain/repositories/accelerometer_repository.dart';
import 'package:cotopaxi_rescue/domain/repositories/chat_message_repository.dart';
import 'package:cotopaxi_rescue/domain/repositories/fall_event_repository.dart';
import 'package:cotopaxi_rescue/domain/repositories/location_repository.dart';
import 'package:cotopaxi_rescue/domain/repositories/position_tracking_repository.dart';
import 'package:cotopaxi_rescue/domain/repositories/weather_repository.dart';
import 'package:cotopaxi_rescue/domain/use_cases/confirm_fall.dart';
import 'package:cotopaxi_rescue/domain/use_cases/detect_fall.dart';
import 'package:cotopaxi_rescue/domain/use_cases/get_weather_at_position.dart';
import 'package:cotopaxi_rescue/domain/use_cases/report_mountaineer_safe.dart';
import 'package:cotopaxi_rescue/domain/use_cases/send_chat_message.dart';
import 'package:cotopaxi_rescue/domain/use_cases/set_simulated_acceleration.dart';
import 'package:cotopaxi_rescue/domain/use_cases/simulate_fall.dart';
import 'package:cotopaxi_rescue/domain/use_cases/start_position_sending.dart';
import 'package:cotopaxi_rescue/domain/use_cases/stop_position_sending.dart';
import 'package:cotopaxi_rescue/domain/use_cases/watch_acceleration.dart';
import 'package:cotopaxi_rescue/domain/use_cases/watch_andinista_position.dart';
import 'package:cotopaxi_rescue/domain/use_cases/watch_fall_alerts.dart';
import 'package:cotopaxi_rescue/domain/use_cases/watch_position_sending_errors.dart';
import 'package:cotopaxi_rescue/domain/use_cases/watch_chat_messages.dart';
import 'package:cotopaxi_rescue/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late _TrackingRepository trackingRepository;
  late _AccelerometerRepository accelerometerRepository;
  late _FallEventRepository fallEventRepository;
  late _ChatMessageRepository chatMessageRepository;
  late _WeatherRepository weatherRepository;

  setUp(() {
    trackingRepository = _TrackingRepository();
    accelerometerRepository = _AccelerometerRepository();
    fallEventRepository = _FallEventRepository();
    chatMessageRepository = _ChatMessageRepository();
    weatherRepository = _WeatherRepository();
  });

  tearDown(() async {
    await accelerometerRepository.dispose();
    await fallEventRepository.dispose();
    await chatMessageRepository.dispose();
    await trackingRepository.dispose();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final locationRepository = _LocationRepository();
    await tester.pumpWidget(
      CotopaxiRescueApp(
        startPositionSending: StartPositionSending(trackingRepository),
        stopPositionSending: StopPositionSending(trackingRepository),
        watchAcceleration: WatchAcceleration(accelerometerRepository),
        setSimulatedAcceleration: SetSimulatedAcceleration(
          accelerometerRepository,
        ),
        simulateFall: SimulateFall(accelerometerRepository),
        detectFall: DetectFall(),
        confirmFall: ConfirmFall(
          locationRepository,
          fallEventRepository,
          chatMessageRepository,
        ),
        reportMountaineerSafe: ReportMountaineerSafe(chatMessageRepository),
        sendChatMessage: SendChatMessage(chatMessageRepository),
        watchChatMessages: WatchChatMessages(chatMessageRepository),
        watchFallAlerts: WatchFallAlerts(fallEventRepository),
        watchAndinistaPosition: WatchAndinistaPosition(trackingRepository),
        watchPositionSendingErrors: WatchPositionSendingErrors(
          trackingRepository,
        ),
        getWeatherAtPosition: GetWeatherAtPosition(weatherRepository),
      ),
    );
  }

  Future<void> enterMountaineer(WidgetTester tester) async {
    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();
  }

  Future<void> triggerSimulatedFall(WidgetTester tester) async {
    await tester.tap(find.text('Abrir simulador'));
    await tester.pumpAndSettle();
    expect(find.text('Usar modo simulado'), findsOneWidget);
    await tester.tap(find.text('Usar modo simulado'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Simular caída'),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Simular caída'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
  }

  testWidgets('muestra la lectura real actualizada del acelerómetro', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(ElevatedButton), findsNWidgets(2));
    await enterMountaineer(tester);

    accelerometerRepository.emitRealReading(0, 0, 12.4);
    await tester.pump();

    expect(find.text('Lectura REAL'), findsOneWidget);
    expect(find.text('Acelerómetro: 12.40 m/s²'), findsOneWidget);
  });

  testWidgets('seleccionar rol y salir regresa al inicio y detiene tracking', (
    tester,
  ) async {
    await pumpApp(tester);
    await enterMountaineer(tester);

    expect(find.text('Pantalla de Andinista'), findsOneWidget);
    expect(trackingRepository.startCalls, 1);
    expect(trackingRepository.startInterval, const Duration(seconds: 15));
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(trackingRepository.stopCalls, 1);
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla de Rescatista'), findsOneWidget);
  });

  testWidgets('permiso de ubicación denegado muestra explicación y no cierra', (
    tester,
  ) async {
    trackingRepository.accessStatus = LocationAccessStatus.denied;
    await pumpApp(tester);
    await enterMountaineer(tester);

    expect(find.text('Pantalla de Andinista'), findsOneWidget);
    expect(
      find.textContaining(
        'Se necesita permiso de ubicación para compartir tu posición',
      ),
      findsOneWidget,
    );
    expect(find.text('Salir'), findsOneWidget);
  });

  testWidgets('el mapa del rescatista actualiza el marcador por stream', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byType(MarkerLayer), findsOneWidget);

    trackingRepository.emitPosition(
      const GeoPosition(latitude: -0.7, longitude: -78.5),
    );
    await tester.pump();

    var markerLayer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    expect(markerLayer.markers.single.point, const LatLng(-0.7, -78.5));

    trackingRepository.emitPosition(
      const GeoPosition(latitude: -1.4, longitude: -78.8),
    );
    await tester.pump();

    markerLayer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    expect(markerLayer.markers.single.point, const LatLng(-1.4, -78.8));
  });

  testWidgets('consulta clima al recibir posición y permite actualizar', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.text('Esperando la posición del andinista.'), findsOneWidget);
    expect(weatherRepository.requestedPositions, isEmpty);

    const position = GeoPosition(latitude: -0.7, longitude: -78.5);
    trackingRepository.emitPosition(position);
    await tester.pumpAndSettle();

    expect(weatherRepository.requestedPositions, [position]);
    expect(find.text('Temperatura: 4.2 °C'), findsOneWidget);
    expect(find.text('Viento: 12.5 km/h'), findsOneWidget);

    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();
    expect(weatherRepository.requestedPositions, [position, position]);
  });

  testWidgets('muestra error del clima y reintenta sin cerrar la pantalla', (
    tester,
  ) async {
    weatherRepository.shouldFail = true;
    await pumpApp(tester);
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();
    trackingRepository.emitPosition(
      const GeoPosition(latitude: -0.7, longitude: -78.5),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se pudo obtener el clima'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('Pantalla de Rescatista'), findsOneWidget);

    weatherRepository.shouldFail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo obtener el clima'), findsNothing);
    expect(find.text('Temperatura: 4.2 °C'), findsOneWidget);
    expect(weatherRepository.requestedPositions, hasLength(2));
  });

  testWidgets('carga historial cronológico y diferencia mensajes del sistema', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await chatMessageRepository.sendSystemMessage('Aviso del sistema');
    await chatMessageRepository.sendUserMessage(
      'Mensaje anterior',
      UserRole.mountaineer,
    );
    await pumpApp(tester);
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Sistema'), findsOneWidget);
    expect(find.text('Andinista'), findsOneWidget);
    final systemMessage = find.text('Aviso del sistema');
    final userMessage = find.text('Mensaje anterior');
    expect(
      tester.getTopLeft(systemMessage).dy,
      lessThan(tester.getTopLeft(userMessage).dy),
    );

    final systemCard = tester.widget<Card>(
      find.ancestor(of: systemMessage, matching: find.byType(Card)).first,
    );
    final userCard = tester.widget<Card>(
      find.ancestor(of: userMessage, matching: find.byType(Card)).first,
    );
    expect(systemCard.color, isNotNull);
    expect(userCard.color, isNull);
  });

  testWidgets('envía desde el rol y recibe mensajes nuevos en tiempo real', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Mensaje del rescatista');
    await tester.tap(find.byTooltip('Enviar mensaje'));
    await tester.pumpAndSettle();

    expect(find.text('Mensaje del rescatista'), findsOneWidget);
    expect(find.text('Rescatista'), findsOneWidget);
    expect(chatMessageRepository.lastSenderRole, UserRole.onDutyRescuer);

    await chatMessageRepository.sendUserMessage(
      'Mensaje del andinista',
      UserRole.mountaineer,
    );
    await tester.pumpAndSettle();

    expect(find.text('Mensaje del andinista'), findsOneWidget);
    expect(find.text('Andinista'), findsOneWidget);
  });

  testWidgets('el sensor real detecta caída libre seguida de impacto', (
    tester,
  ) async {
    await pumpApp(tester);
    await enterMountaineer(tester);

    accelerometerRepository.emitRealReading(0, 0, 0.5);
    await tester.pump();
    accelerometerRepository.emitRealReading(0, 0, 25);
    await tester.pump();

    expect(find.text('Posible caída. Alerta en 20 segundos.'), findsOneWidget);
    expect(find.text('Lectura REAL'), findsOneWidget);
  });

  testWidgets('simular caída y confirmar Estoy bien no genera alerta', (
    tester,
  ) async {
    await pumpApp(tester);
    await enterMountaineer(tester);
    await triggerSimulatedFall(tester);

    expect(find.text('Lectura SIMULADA'), findsOneWidget);
    expect(find.text('Posible caída. Alerta en 20 segundos.'), findsOneWidget);

    await tester.tap(find.text('Estoy bien'));
    await tester.pumpAndSettle();

    expect(fallEventRepository.savedEvents, isEmpty);
    expect(chatMessageRepository.sentMessages, ['El andinista está bien.']);
    expect(find.text('El andinista está bien.'), findsOneWidget);
  });

  testWidgets('sin respuesta guarda caída, mensaje y alerta al rescatista', (
    tester,
  ) async {
    await pumpApp(tester);
    await enterMountaineer(tester);
    await triggerSimulatedFall(tester);

    await tester.pump(const Duration(seconds: 20));
    await tester.pump();

    expect(fallEventRepository.savedEvents, hasLength(1));
    expect(fallEventRepository.savedEvents.single.position, isNotNull);
    expect(fallEventRepository.savedEvents.single.isSimulated, isTrue);
    expect(
      chatMessageRepository.sentMessages.single,
      'ALERTA: El andinista no respondió y se confirmó una posible caída.',
    );

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.text('ALERTA DE CAÍDA RECIBIDA'), findsOneWidget);
  });
}

class _TrackingRepository implements PositionTrackingRepository {
  int startCalls = 0;
  int stopCalls = 0;
  Duration? startInterval;
  LocationAccessStatus accessStatus = LocationAccessStatus.granted;
  final StreamController<GeoPosition> _positions =
      StreamController<GeoPosition>.broadcast(sync: true);
  final StreamController<PositionSendingError> _errors =
      StreamController<PositionSendingError>.broadcast(sync: true);

  @override
  Future<LocationAccessStatus> startSendingPositions({
    required Duration interval,
  }) async {
    startCalls++;
    startInterval = interval;
    return accessStatus;
  }

  @override
  Future<void> stopSendingPositions() async {
    stopCalls++;
  }

  @override
  Stream<GeoPosition> watchAndinistaPosition() => _positions.stream;

  @override
  Stream<PositionSendingError> watchSendingErrors() => _errors.stream;

  void emitPosition(GeoPosition position) => _positions.add(position);

  Future<void> dispose() async {
    await _positions.close();
    await _errors.close();
  }
}

class _WeatherRepository implements WeatherRepository {
  final List<GeoPosition> requestedPositions = [];
  bool shouldFail = false;

  @override
  Future<WeatherConditions> getWeatherAt(GeoPosition position) async {
    requestedPositions.add(position);
    if (shouldFail) throw Exception('Open-Meteo unavailable');
    return const WeatherConditions(temperatureCelsius: 4.2, windSpeedKmh: 12.5);
  }
}

class _AccelerometerRepository implements AccelerometerRepository {
  final StreamController<AccelerationReading> _realReadings =
      StreamController<AccelerationReading>.broadcast(sync: true);
  final StreamController<AccelerationReading> _simulatedReadings =
      StreamController<AccelerationReading>.broadcast(sync: true);
  AccelerationReading _currentSimulatedReading = const AccelerationReading(
    x: 0,
    y: 0,
    z: 9.8,
    isSimulated: true,
  );

  void emitRealReading(double x, double y, double z) {
    _realReadings.add(
      AccelerationReading(x: x, y: y, z: z, isSimulated: false),
    );
  }

  @override
  Stream<AccelerationReading> watchRealReadings() => _realReadings.stream;

  @override
  Stream<AccelerationReading> watchSimulatedReadings() async* {
    yield _currentSimulatedReading;
    yield* _simulatedReadings.stream;
  }

  @override
  Future<void> setSimulatedAcceleration(double magnitude) async {
    _emitSimulatedReading(magnitude);
  }

  @override
  Future<void> simulateFall() async {
    _emitSimulatedReading(0.5);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _emitSimulatedReading(25);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _emitSimulatedReading(9.8);
  }

  void _emitSimulatedReading(double magnitude) {
    _currentSimulatedReading = AccelerationReading(
      x: 0,
      y: 0,
      z: magnitude,
      isSimulated: true,
    );
    _simulatedReadings.add(_currentSimulatedReading);
  }

  Future<void> dispose() async {
    await _realReadings.close();
    await _simulatedReadings.close();
  }
}

class _LocationRepository implements LocationRepository {
  @override
  Future<GeoPosition?> getCurrentPosition() async {
    return const GeoPosition(latitude: -0.6833, longitude: -78.4333);
  }
}

class _FallEventRepository implements FallEventRepository {
  final List<FallEvent> savedEvents = [];
  final StreamController<List<FallEvent>> _changes =
      StreamController<List<FallEvent>>.broadcast(sync: true);

  @override
  Future<void> saveConfirmedFall(FallEvent event) async {
    savedEvents.add(event);
    _changes.add(List.unmodifiable(savedEvents));
  }

  @override
  Stream<List<FallEvent>> watchConfirmedFalls() async* {
    yield List.unmodifiable(savedEvents);
    yield* _changes.stream;
  }

  Future<void> dispose() => _changes.close();
}

class _ChatMessageRepository implements ChatMessageRepository {
  final List<String> sentMessages = [];
  final List<ChatMessage> _messages = [];
  final StreamController<List<ChatMessage>> _changes =
      StreamController<List<ChatMessage>>.broadcast(sync: true);
  UserRole? lastSenderRole;

  @override
  Future<ChatMessage> sendSystemMessage(String message) {
    sentMessages.add(message);
    return _recordMessage(
      senderRole: 'sistema',
      isSystem: true,
      message: message,
    );
  }

  @override
  Future<ChatMessage> sendUserMessage(String message, UserRole senderRole) {
    lastSenderRole = senderRole;
    return _recordMessage(
      senderRole: senderRole == UserRole.mountaineer
          ? 'andinista'
          : 'rescatista',
      isSystem: false,
      message: message,
    );
  }

  Future<ChatMessage> _recordMessage({
    required String senderRole,
    required bool isSystem,
    required String message,
  }) async {
    final chatMessage = ChatMessage(
      id: '${_messages.length}',
      senderRole: senderRole,
      isSystem: isSystem,
      message: message,
      createdAt: DateTime.utc(
        2026,
        1,
        1,
      ).add(Duration(seconds: _messages.length)),
    );
    _messages.add(chatMessage);
    _changes.add(List.unmodifiable(_messages));
    return chatMessage;
  }

  @override
  Stream<List<ChatMessage>> watchMessages() async* {
    yield List.unmodifiable(_messages);
    yield* _changes.stream;
  }

  Future<void> dispose() => _changes.close();
}
