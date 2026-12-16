import 'package:material_ui/material_ui.dart';

import 'presentation/pages/startup_page.dart';

void main() {
  runApp(const CotopaxiRescueApp());
}

class CotopaxiRescueApp extends StatelessWidget {
  const CotopaxiRescueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Rescate Andino',
      home: StartupPage(),
    );
  }
}
