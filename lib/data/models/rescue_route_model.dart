import '../../domain/entities/rescue_route.dart';

class RescueRouteModel {
  const RescueRouteModel({
    required this.id,
    required this.name,
    required this.mountain,
  });

  factory RescueRouteModel.fromMap(Map<String, Object?> map) {
    return RescueRouteModel(
      id: map['id'] as String,
      name: map['name'] as String,
      mountain: map['mountain'] as String,
    );
  }

  final String id;
  final String name;
  final String mountain;

  RescueRoute toEntity() {
    return RescueRoute(id: id, name: name, mountain: mountain);
  }
}
