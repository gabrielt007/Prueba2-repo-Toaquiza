import 'package:material_ui/material_ui.dart';

import 'data/repositories/position_tracking_repository_impl.dart';
import 'domain/entities/rescue_user.dart';
import 'domain/use_cases/start_position_sending.dart';
import 'domain/use_cases/stop_position_sending.dart';
import 'presentation/pages/role_page.dart';
import 'presentation/pages/startup_page.dart';

void main() {
  final trackingRepository = PositionTrackingRepositoryImpl();
  runApp(
    CotopaxiRescueApp(
      startPositionSending: StartPositionSending(trackingRepository),
      stopPositionSending: StopPositionSending(trackingRepository),
    ),
  );
}

class CotopaxiRescueApp extends StatefulWidget {
  const CotopaxiRescueApp({
    required this.startPositionSending,
    required this.stopPositionSending,
    super.key,
  });

  final StartPositionSending startPositionSending;
  final StopPositionSending stopPositionSending;

  @override
  State<CotopaxiRescueApp> createState() => _CotopaxiRescueAppState();
}

class _CotopaxiRescueAppState extends State<CotopaxiRescueApp> {
  UserRole? _selectedRole;

  Future<void> _enterRole(UserRole role) async {
    await widget.startPositionSending();
    if (!mounted) return;
    setState(() => _selectedRole = role);
  }

  Future<void> _exitRole() async {
    await widget.stopPositionSending();
    if (!mounted) return;
    setState(() => _selectedRole = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rescate Andino',
      home: _selectedRole == null
          ? StartupPage(onSelectRole: _enterRole)
          : RolePage(role: _selectedRole!, onExit: _exitRole),
    );
  }
}
