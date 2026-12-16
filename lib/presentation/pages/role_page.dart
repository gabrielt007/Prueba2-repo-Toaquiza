import 'package:material_ui/material_ui.dart';

import '../../domain/entities/rescue_user.dart';

class RolePage extends StatelessWidget {
  const RolePage({required this.role, required this.onExit, super.key});

  final UserRole role;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final roleName = switch (role) {
      UserRole.mountaineer => 'Andinista',
      UserRole.onDutyRescuer => 'Rescatista',
    };

    return Scaffold(
      appBar: AppBar(title: Text('Rol: $roleName')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pantalla de $roleName'),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: onExit, child: const Text('Salir')),
          ],
        ),
      ),
    );
  }
}
