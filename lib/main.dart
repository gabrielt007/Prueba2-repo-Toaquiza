import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/data_sources/device_accelerometer_data_source.dart';
import 'data/data_sources/location_data_source.dart';
import 'data/repositories/accelerometer_repository_impl.dart';
import 'data/repositories/chat_message_repository_impl.dart';
import 'data/repositories/fall_event_repository_impl.dart';
import 'data/repositories/location_repository_impl.dart';
import 'data/repositories/position_tracking_repository_impl.dart';
import 'data/repositories/weather_repository_impl.dart';
import 'domain/entities/rescue_user.dart';
import 'domain/entities/location_access_status.dart';
import 'domain/use_cases/confirm_fall.dart';
import 'domain/use_cases/detect_fall.dart';
import 'domain/use_cases/get_weather_at_position.dart';
import 'domain/use_cases/report_mountaineer_safe.dart';
import 'domain/use_cases/send_chat_message.dart';
import 'domain/use_cases/set_simulated_acceleration.dart';
import 'domain/use_cases/simulate_fall.dart';
import 'domain/use_cases/start_position_sending.dart';
import 'domain/use_cases/stop_position_sending.dart';
import 'domain/use_cases/watch_acceleration.dart';
import 'domain/use_cases/watch_andinista_position.dart';
import 'domain/use_cases/watch_fall_alerts.dart';
import 'domain/use_cases/watch_position_sending_errors.dart';
import 'domain/use_cases/watch_chat_messages.dart';
import 'presentation/pages/role_page.dart';
import 'presentation/pages/startup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
    throw StateError(
      'Define SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY mediante --dart-define.',
    );
  }
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  final client = Supabase.instance.client;
  final locationDataSource = LocationDataSource();
  final trackingRepository = PositionTrackingRepositoryImpl(
    client,
    locationDataSource,
  );
  final weatherRepository = WeatherRepositoryImpl(http.Client());
  final accelerometerRepository = AccelerometerRepositoryImpl(
    DeviceAccelerometerDataSource(),
  );
  final chatMessageRepository = ChatMessageRepositoryImpl(client);
  final fallEventRepository = FallEventRepositoryImpl(client);
  runApp(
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
        LocationRepositoryImpl(locationDataSource),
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

class CotopaxiRescueApp extends StatefulWidget {
  const CotopaxiRescueApp({
    required this.startPositionSending,
    required this.stopPositionSending,
    required this.watchAcceleration,
    required this.setSimulatedAcceleration,
    required this.simulateFall,
    required this.detectFall,
    required this.confirmFall,
    required this.reportMountaineerSafe,
    required this.sendChatMessage,
    required this.watchChatMessages,
    required this.watchFallAlerts,
    required this.watchAndinistaPosition,
    required this.watchPositionSendingErrors,
    required this.getWeatherAtPosition,
    super.key,
  });

  final StartPositionSending startPositionSending;
  final StopPositionSending stopPositionSending;
  final WatchAcceleration watchAcceleration;
  final SetSimulatedAcceleration setSimulatedAcceleration;
  final SimulateFall simulateFall;
  final DetectFall detectFall;
  final ConfirmFall confirmFall;
  final ReportMountaineerSafe reportMountaineerSafe;
  final SendChatMessage sendChatMessage;
  final WatchChatMessages watchChatMessages;
  final WatchFallAlerts watchFallAlerts;
  final WatchAndinistaPosition watchAndinistaPosition;
  final WatchPositionSendingErrors watchPositionSendingErrors;
  final GetWeatherAtPosition getWeatherAtPosition;

  @override
  State<CotopaxiRescueApp> createState() => _CotopaxiRescueAppState();
}

class _CotopaxiRescueAppState extends State<CotopaxiRescueApp> {
  UserRole? _selectedRole;
  LocationAccessStatus? _locationAccessStatus;

  Future<void> _enterRole(UserRole role) async {
    LocationAccessStatus? locationAccessStatus;
    if (role == UserRole.mountaineer) {
      locationAccessStatus = await widget.startPositionSending();
    }
    if (!mounted) return;
    setState(() {
      _selectedRole = role;
      _locationAccessStatus = locationAccessStatus;
    });
  }

  Future<void> _exitRole() async {
    await widget.stopPositionSending();
    if (!mounted) return;
    setState(() {
      _selectedRole = null;
      _locationAccessStatus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rescate Andino',
      home: _selectedRole == null
          ? StartupPage(onSelectRole: _enterRole)
          : RolePage(
              role: _selectedRole!,
              locationAccessStatus: _locationAccessStatus,
              onExit: _exitRole,
              watchAcceleration: widget.watchAcceleration,
              setSimulatedAcceleration: widget.setSimulatedAcceleration,
              simulateFall: widget.simulateFall,
              detectFall: widget.detectFall,
              confirmFall: widget.confirmFall,
              reportMountaineerSafe: widget.reportMountaineerSafe,
              sendChatMessage: widget.sendChatMessage,
              watchChatMessages: widget.watchChatMessages,
              watchFallAlerts: widget.watchFallAlerts,
              watchAndinistaPosition: widget.watchAndinistaPosition,
              watchPositionSendingErrors: widget.watchPositionSendingErrors,
              getWeatherAtPosition: widget.getWeatherAtPosition,
            ),
    );
  }
}
