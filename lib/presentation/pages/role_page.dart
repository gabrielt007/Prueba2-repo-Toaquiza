import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/acceleration_reading.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/fall_event.dart';
import '../../domain/entities/geo_position.dart';
import '../../domain/entities/location_access_status.dart';
import '../../domain/entities/position_sending_error.dart';
import '../../domain/entities/rescue_user.dart';
import '../../domain/entities/weather_conditions.dart';
import '../../domain/use_cases/confirm_fall.dart';
import '../../domain/use_cases/detect_fall.dart';
import '../../domain/use_cases/get_weather_at_position.dart';
import '../../domain/use_cases/report_mountaineer_safe.dart';
import '../../domain/use_cases/send_chat_message.dart';
import '../../domain/use_cases/set_simulated_acceleration.dart';
import '../../domain/use_cases/simulate_fall.dart';
import '../../domain/use_cases/watch_acceleration.dart';
import '../../domain/use_cases/watch_andinista_position.dart';
import '../../domain/use_cases/watch_fall_alerts.dart';
import '../../domain/use_cases/watch_position_sending_errors.dart';
import '../../domain/use_cases/watch_chat_messages.dart';

class RolePage extends StatefulWidget {
  const RolePage({
    required this.role,
    required this.locationAccessStatus,
    required this.onExit,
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

  final UserRole role;
  final LocationAccessStatus? locationAccessStatus;
  final Future<void> Function() onExit;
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
  State<RolePage> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  static const int _countdownDuration = 20;

  StreamSubscription<AccelerationReading>? _accelerationSubscription;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;
  StreamSubscription<List<FallEvent>>? _alertsSubscription;
  StreamSubscription<GeoPosition>? _positionSubscription;
  StreamSubscription<PositionSendingError>? _positionErrorsSubscription;
  Timer? _countdownTimer;
  final TextEditingController _chatMessageController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  final MapController _mapController = MapController();
  double _accelerationMagnitude = 9.8;
  double _simulatedMagnitude = 9.8;
  GeoPosition? _andinistaPosition;
  bool _isSimulated = false;
  bool _mapReady = false;
  bool _isLoadingWeather = false;
  bool _weatherFailed = false;
  bool _hasRequestedInitialWeather = false;
  bool _fallWasSimulated = false;
  bool _isSendingSafeMessage = false;
  bool _isSendingChatMessage = false;
  bool _isSavingFall = false;
  int? _countdownSeconds;
  int _weatherRequestId = 0;
  WeatherConditions? _weather;
  List<ChatMessage> _chatMessages = const [];
  List<FallEvent> _fallAlerts = const [];
  PositionSendingError? _positionSendingError;

  bool get _isMountaineer => widget.role == UserRole.mountaineer;

  @override
  void initState() {
    super.initState();
    _messagesSubscription = widget.watchChatMessages().listen((messages) {
      if (mounted) {
        setState(() => _mergeChatMessages(messages));
        _scrollChatToLatest();
      }
    }, onError: _handleStreamError);
    if (_isMountaineer) {
      _subscribeToAcceleration();
      _positionErrorsSubscription = widget.watchPositionSendingErrors().listen((
        error,
      ) {
        if (mounted) setState(() => _positionSendingError = error);
      }, onError: _handleStreamError);
    } else {
      _alertsSubscription = widget.watchFallAlerts().listen((alerts) {
        if (mounted) setState(() => _fallAlerts = alerts);
      }, onError: _handleStreamError);
      _positionSubscription = widget.watchAndinistaPosition().listen(
        _onAndinistaPosition,
        onError: _handleStreamError,
      );
    }
  }

  void _onAndinistaPosition(GeoPosition position) {
    if (!mounted) return;
    setState(() => _andinistaPosition = position);
    if (!_hasRequestedInitialWeather) {
      _hasRequestedInitialWeather = true;
      unawaited(_loadWeather(position));
    }
    if (_mapReady) {
      _mapController.move(LatLng(position.latitude, position.longitude), 14);
    }
  }

  Future<void> _loadWeather(GeoPosition position) async {
    final requestId = ++_weatherRequestId;
    setState(() {
      _isLoadingWeather = true;
      _weatherFailed = false;
      _weather = null;
    });
    try {
      final weather = await widget.getWeatherAtPosition(position);
      if (!mounted || requestId != _weatherRequestId) return;
      setState(() {
        _weather = weather;
        _isLoadingWeather = false;
      });
    } catch (_) {
      if (!mounted || requestId != _weatherRequestId) return;
      setState(() {
        _weather = null;
        _weatherFailed = true;
        _isLoadingWeather = false;
      });
    }
  }

  void _refreshWeather() {
    final position = _andinistaPosition;
    if (position == null || _isLoadingWeather) return;
    unawaited(_loadWeather(position));
  }

  void _subscribeToAcceleration() {
    _accelerationSubscription = widget
        .watchAcceleration(simulated: _isSimulated)
        .listen((reading) {
          if (!mounted || reading.isSimulated != _isSimulated) return;
          setState(() => _accelerationMagnitude = reading.magnitude);
          if (_countdownSeconds == null && widget.detectFall(reading)) {
            _fallWasSimulated = reading.isSimulated;
            _startCountdown();
          }
        }, onError: _handleStreamError);
  }

  void _setSimulationMode(bool enabled) {
    final previousSubscription = _accelerationSubscription;
    _accelerationSubscription = null;
    widget.detectFall.reset();
    if (!mounted) return;
    setState(() => _isSimulated = enabled);
    if (previousSubscription != null) {
      unawaited(previousSubscription.cancel());
    }
    _subscribeToAcceleration();
    if (enabled) {
      unawaited(_updateSimulatedAcceleration(_simulatedMagnitude));
    }
  }

  Future<void> _updateSimulatedAcceleration(double magnitude) async {
    try {
      await widget.setSimulatedAcceleration(magnitude);
    } catch (error) {
      _showError('No se pudo actualizar la lectura simulada: $error');
    }
  }

  void _startCountdown() {
    setState(() => _countdownSeconds = _countdownDuration);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = _countdownSeconds;
      if (remaining == null) {
        timer.cancel();
        return;
      }
      if (remaining <= 1) {
        timer.cancel();
        setState(() => _countdownSeconds = 0);
        unawaited(_confirmFall());
      } else {
        setState(() => _countdownSeconds = remaining - 1);
      }
    });
  }

  Future<void> _confirmFall() async {
    if (_isSavingFall) return;
    setState(() => _isSavingFall = true);
    try {
      final message = await widget.confirmFall(isSimulated: _fallWasSimulated);
      if (mounted) {
        setState(() {
          _countdownSeconds = null;
          _appendChatMessage(message);
        });
      }
    } catch (error) {
      _showError('No se pudo guardar la alerta de caída: $error');
    } finally {
      if (mounted) setState(() => _isSavingFall = false);
    }
  }

  Future<void> _reportSafe() async {
    _countdownTimer?.cancel();
    setState(() {
      _countdownSeconds = null;
      _isSendingSafeMessage = true;
    });
    try {
      final message = await widget.reportMountaineerSafe();
      if (mounted) setState(() => _appendChatMessage(message));
    } catch (error) {
      _showError('No se pudo enviar el mensaje del sistema: $error');
    } finally {
      if (mounted) setState(() => _isSendingSafeMessage = false);
    }
  }

  void _appendChatMessage(ChatMessage message) {
    if (_chatMessages.any((existing) => existing.id == message.id)) return;
    _chatMessages = [..._chatMessages, message]
      ..sort((first, second) => first.createdAt.compareTo(second.createdAt));
    _scrollChatToLatest();
  }

  void _mergeChatMessages(List<ChatMessage> messages) {
    final messagesById = {
      for (final message in _chatMessages) message.id: message,
    };
    for (final message in messages) {
      messagesById[message.id] = message;
    }
    _chatMessages = messagesById.values.toList()
      ..sort((first, second) => first.createdAt.compareTo(second.createdAt));
  }

  void _scrollChatToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.jumpTo(
          _chatScrollController.position.maxScrollExtent,
        );
      }
    });
  }

  Future<void> _sendChatMessage() async {
    final message = _chatMessageController.text.trim();
    if (message.isEmpty || _isSendingChatMessage) return;

    setState(() => _isSendingChatMessage = true);
    try {
      final sentMessage = await widget.sendChatMessage(
        message: message,
        senderRole: widget.role,
      );
      if (!mounted) return;
      _chatMessageController.clear();
      setState(() => _appendChatMessage(sentMessage));
    } catch (error) {
      _showError('No se pudo enviar el mensaje: $error');
    } finally {
      if (mounted) setState(() => _isSendingChatMessage = false);
    }
  }

  void _openSimulator() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Simulador de acelerómetro'),
                    SwitchListTile(
                      title: const Text('Usar modo simulado'),
                      value: _isSimulated,
                      onChanged: (enabled) {
                        _setSimulationMode(enabled);
                        setModalState(() {});
                      },
                    ),
                    Text(
                      'Lectura simulada: '
                      '${_simulatedMagnitude.toStringAsFixed(1)} m/s²',
                    ),
                    Slider(
                      min: 0,
                      max: 30,
                      divisions: 60,
                      label: '${_simulatedMagnitude.toStringAsFixed(1)} m/s²',
                      value: _simulatedMagnitude,
                      onChanged: (value) {
                        setModalState(() => _simulatedMagnitude = value);
                        _simulatedMagnitude = value;
                        unawaited(_updateSimulatedAcceleration(value));
                      },
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final navigator = Navigator.of(modalContext);
                        try {
                          if (!_isSimulated) _setSimulationMode(true);
                          if (!mounted || !navigator.mounted) return;
                          navigator.pop();
                          await widget.simulateFall();
                        } catch (error) {
                          _showError('No se pudo simular la caída: $error');
                        }
                      },
                      child: const Text('Simular caída'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _exitRole() async {
    _countdownTimer?.cancel();
    if (_accelerationSubscription != null) {
      unawaited(_accelerationSubscription!.cancel());
    }
    if (_messagesSubscription != null) {
      unawaited(_messagesSubscription!.cancel());
    }
    if (_alertsSubscription != null) {
      unawaited(_alertsSubscription!.cancel());
    }
    if (_positionSubscription != null) {
      unawaited(_positionSubscription!.cancel());
    }
    if (_positionErrorsSubscription != null) {
      unawaited(_positionErrorsSubscription!.cancel());
    }
    await widget.onExit();
  }

  void _handleStreamError(Object error, StackTrace stackTrace) {
    _showError('Error de conexión con el sensor o los datos: $error');
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _weatherRequestId++;
    _countdownTimer?.cancel();
    widget.detectFall.reset();
    unawaited(_accelerationSubscription?.cancel());
    unawaited(_messagesSubscription?.cancel());
    unawaited(_alertsSubscription?.cancel());
    unawaited(_positionSubscription?.cancel());
    unawaited(_positionErrorsSubscription?.cancel());
    _chatMessageController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roleName = _isMountaineer ? 'Andinista' : 'Rescatista';
    return Scaffold(
      appBar: AppBar(
        title: Text('Rol: $roleName'),
        actions: [TextButton(onPressed: _exitRole, child: const Text('Salir'))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isMountaineer ? _buildMountaineerBody() : _buildRescuerBody(),
      ),
    );
  }

  Widget _buildMountaineerBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Pantalla de Andinista'),
        if (_locationAccessMessage != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_locationAccessMessage!),
            ),
          ),
        if (_positionSendingError != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_positionSendingError!.message),
            ),
          ),
        const SizedBox(height: 12),
        _buildAccelerationReading(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _openSimulator,
            child: const Text('Abrir simulador'),
          ),
        ),
        if (_countdownSeconds != null) _buildCountdown(),
        const Divider(),
        const Text('Chat'),
        Expanded(child: _buildChatMessages()),
        _buildChatInput(),
      ],
    );
  }

  String? get _locationAccessMessage {
    return switch (widget.locationAccessStatus) {
      LocationAccessStatus.denied =>
        'Se necesita permiso de ubicación para compartir tu posición en la '
            'ruta de ascenso, permitir el seguimiento del rescatista y '
            'reportarla en caso de alerta o caída. Puedes continuar sin '
            'compartir la ubicación.',
      LocationAccessStatus.deniedForever =>
        'El permiso de ubicación está bloqueado. Actívalo en la configuración '
            'del dispositivo para compartir tu posición en la ruta y reportarla '
            'en caso de alerta o caída. La aplicación seguirá abierta.',
      LocationAccessStatus.serviceDisabled =>
        'Activa la ubicación del dispositivo para compartir tu posición en la '
            'ruta de ascenso y reportarla en caso de alerta o caída.',
      LocationAccessStatus.granted || null => null,
    };
  }

  Widget _buildRescuerBody() {
    final latestAlert = _fallAlerts.isEmpty ? null : _fallAlerts.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Pantalla de Rescatista'),
        if (latestAlert != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber),
              title: const Text('ALERTA DE CAÍDA RECIBIDA'),
              subtitle: Text(latestAlert.details),
            ),
          ),
        _buildWeatherCard(),
        const SizedBox(height: 8),
        Expanded(flex: 3, child: _buildMap()),
        const Divider(),
        const Text('Chat'),
        Expanded(flex: 1, child: _buildChatMessages()),
        _buildChatInput(),
      ],
    );
  }

  Widget _buildWeatherCard() {
    final position = _andinistaPosition;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Clima en la posición del andinista'),
            const SizedBox(height: 4),
            if (position == null)
              const Text('Esperando la posición del andinista.')
            else if (_isLoadingWeather)
              const Text('Consultando clima...')
            else if (_weatherFailed)
              const Text('No se pudo obtener el clima')
            else if (_weather != null) ...[
              Text(
                'Temperatura: '
                '${_weather!.temperatureCelsius.toStringAsFixed(1)} °C',
              ),
              Text('Viento: ${_weather!.windSpeedKmh.toStringAsFixed(1)} km/h'),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: position == null || _isLoadingWeather
                    ? null
                    : _refreshWeather,
                child: Text(_weatherFailed ? 'Reintentar' : 'Actualizar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    final position = _andinistaPosition;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: const LatLng(-0.6833, -78.4333),
          initialZoom: 10,
          onMapReady: () {
            _mapReady = true;
            final latestPosition = _andinistaPosition;
            if (latestPosition != null) {
              _mapController.move(
                LatLng(latestPosition.latitude, latestPosition.longitude),
                14,
              );
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'ec.edu.epn.cotopaxi_rescue',
          ),
          MarkerLayer(
            markers: position == null
                ? const []
                : [
                    Marker(
                      point: LatLng(position.latitude, position.longitude),
                      width: 48,
                      height: 48,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 42,
                      ),
                    ),
                  ],
          ),
          ExpandableAttributionLayer(
            initialExpansionDuration: null,
            expandedBuilder: (context) =>
                const Text('© OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }

  Widget _buildChatMessages() {
    return ListView.builder(
      controller: _chatScrollController,
      itemCount: _chatMessages.length,
      itemBuilder: (context, index) {
        final message = _chatMessages[index];
        final senderName = switch (message.senderRole) {
          'andinista' => 'Andinista',
          'rescatista' => 'Rescatista',
          'sistema' => 'Sistema',
          _ => message.senderRole,
        };
        return Card(
          color: message.isSystem
              ? Theme.of(context).colorScheme.secondaryContainer
              : null,
          child: ListTile(
            leading: Icon(
              message.isSystem ? Icons.info_outline : Icons.person_outline,
            ),
            title: Text(message.isSystem ? 'Sistema' : senderName),
            subtitle: Text(message.message),
          ),
        );
      },
    );
  }

  Widget _buildChatInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _chatMessageController,
              decoration: const InputDecoration(
                hintText: 'Escribe un mensaje',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _sendChatMessage(),
            ),
          ),
          IconButton(
            tooltip: 'Enviar mensaje',
            onPressed: _isSendingChatMessage ? null : _sendChatMessage,
            icon: _isSendingChatMessage
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
          ),
        ],
      ),
    );
  }

  Widget _buildAccelerationReading() {
    return Card(
      child: ListTile(
        title: Text(
          'Acelerómetro: ${_accelerationMagnitude.toStringAsFixed(2)} m/s²',
        ),
        subtitle: Text(_isSimulated ? 'Lectura SIMULADA' : 'Lectura REAL'),
      ),
    );
  }

  Widget _buildCountdown() {
    final seconds = _countdownSeconds!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              seconds == 0
                  ? 'Enviando alerta...'
                  : 'Posible caída. Alerta en $seconds segundos.',
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _isSavingFall || _isSendingSafeMessage
                  ? null
                  : _reportSafe,
              child: Text(_isSendingSafeMessage ? 'Enviando...' : 'Estoy bien'),
            ),
          ],
        ),
      ),
    );
  }
}
