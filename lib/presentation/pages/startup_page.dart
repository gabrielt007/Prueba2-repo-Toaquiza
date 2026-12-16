import 'package:material_ui/material_ui.dart';

import '../../domain/entities/rescue_user.dart';

class StartupPage extends StatelessWidget {
  const StartupPage({required this.onSelectRole, super.key});

  final ValueChanged<UserRole> onSelectRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rescate Andino')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => onSelectRole(UserRole.mountaineer),
              child: const Text('Entrar como andinista'),
            ),
            ElevatedButton(
              onPressed: () => onSelectRole(UserRole.onDutyRescuer),
              child: const Text('Entrar como rescatista'),
            ),
          ],
        ),
      ),
    );
  }
}
