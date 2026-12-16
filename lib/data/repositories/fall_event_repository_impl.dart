import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/fall_event.dart';
import '../../domain/entities/geo_position.dart';
import '../../domain/repositories/fall_event_repository.dart';

class FallEventRepositoryImpl implements FallEventRepository {
  const FallEventRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<void> saveConfirmedFall(FallEvent event) async {
    await _client.from('fall_events').insert({
      'status': 'confirmed_fall',
      'latitude': event.position?.latitude,
      'longitude': event.position?.longitude,
      'is_simulated': event.isSimulated,
      'details': event.details,
    });
  }

  @override
  Stream<List<FallEvent>> watchConfirmedFalls() {
    return _client
        .from('fall_events')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map(
          (rows) => rows
              .where((row) => row['status'] == 'confirmed_fall')
              .map(
                (row) => FallEvent(
                  position: _positionFromRow(row),
                  isSimulated: row['is_simulated'] as bool? ?? false,
                  details: row['details'] as String? ?? '',
                ),
              )
              .toList(growable: false),
        );
  }

  GeoPosition? _positionFromRow(Map<String, dynamic> row) {
    final latitude = row['latitude'] as num?;
    final longitude = row['longitude'] as num?;
    if (latitude == null || longitude == null) return null;
    return GeoPosition(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }
}
