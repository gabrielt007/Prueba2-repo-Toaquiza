enum UserRole { mountaineer, onDutyRescuer }

class RescueUser {
  const RescueUser({
    required this.id,
    required this.role,
  });

  final String id;
  final UserRole role;
}
