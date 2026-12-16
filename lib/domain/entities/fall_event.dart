import 'geo_position.dart';

class FallEvent {
  const FallEvent({
    required this.position,
    required this.isSimulated,
    required this.details,
  });

  final GeoPosition? position;
  final bool isSimulated;
  final String details;
}
