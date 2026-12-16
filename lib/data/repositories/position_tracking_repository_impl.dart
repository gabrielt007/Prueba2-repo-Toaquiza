import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/geo_position.dart';
import '../../domain/entities/location_access_status.dart';
import '../../domain/entities/position_sending_error.dart';
import '../../domain/repositories/position_tracking_repository.dart';
import '../data_sources/location_data_source.dart';

class PositionTrackingRepositoryImpl implements PositionTrackingRepository {
  PositionTrackingRepositoryImpl(this._client, this._locationDataSource);

  final SupabaseClient _client;
  final LocationDataSource _locationDataSource;
  final StreamController<PositionSendingError> _errors =
      StreamController<PositionSendingError>.broadcast();

  Timer? _timer;
  int _trackingSession = 0;
  bool _isSavingPosition = false;

  @override
  Future<LocationAccessStatus> startSendingPositions({
    required Duration interval,
  }) async {
    if (_timer?.isActive ?? false) return LocationAccessStatus.granted;

    final accessStatus = await _locationDataSource.requestAccess();
    if (accessStatus != LocationAccessStatus.granted) return accessStatus;

    final trackingSession = ++_trackingSession;
    _timer = Timer.periodic(interval, (_) {
      unawaited(_saveCurrentPosition(trackingSession));
    });
    return accessStatus;
  }

  @override
  Future<void> stopSendingPositions() async {
    _trackingSession++;
    _timer?.cancel();
    _timer = null;
  }

  @override
  Stream<GeoPosition> watchAndinistaPosition() {
    return _client
        .from('positions')
        .stream(primaryKey: ['id'])
        .eq('role', 'andinista')
        .order('created_at')
        .map((rows) {
          if (rows.isEmpty) return <GeoPosition>[];

          final row = rows.last;
          final latitude = row['latitude'] as num?;
          final longitude = row['longitude'] as num?;
          if (latitude == null || longitude == null) return <GeoPosition>[];

          return [
            GeoPosition(
              latitude: latitude.toDouble(),
              longitude: longitude.toDouble(),
              altitude: (row['altitude'] as num?)?.toDouble(),
            ),
          ];
        })
        .expand((positions) => positions);
  }

  @override
  Stream<PositionSendingError> watchSendingErrors() => _errors.stream;

  Future<void> _saveCurrentPosition(int trackingSession) async {
    if (_isSavingPosition || trackingSession != _trackingSession) return;
    _isSavingPosition = true;
    try {
      final position = await _locationDataSource.getCurrentPosition();
      if (trackingSession != _trackingSession) return;
      if (position == null) {
        _errors.add(
          const PositionSendingError(
            'No se obtuvo una ubicación; se volverá a intentar en 15 segundos.',
          ),
        );
        return;
      }

      await _client.from('positions').insert({
        'role': 'andinista',
        'latitude': position.latitude,
        'longitude': position.longitude,
        'altitude': position.altitude,
      });
    } catch (error) {
      _errors.add(
        PositionSendingError('No se pudo enviar la posición: $error'),
      );
    } finally {
      _isSavingPosition = false;
    }
  }
}
