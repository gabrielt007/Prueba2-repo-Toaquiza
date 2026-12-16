import 'package:material_ui/material_ui.dart';

class StartupPage extends StatelessWidget {
  const StartupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rescate Andino')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Proyecto base listo'),
            SizedBox(height: 8),
            Text('Arquitectura separada: domain · data · presentation'),
          ],
        ),
      ),
    );
  }
}
