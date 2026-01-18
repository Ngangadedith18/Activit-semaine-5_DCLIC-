import 'package:flutter/material.dart';
import 'ui/redacteur_interface.dart';

//void main() {
  //runApp(MonApplication());
//}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MonApplication());
}


class MonApplication extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des rédacteurs',
      debugShowCheckedModeBanner: false,
      home: RedacteurInterface(),
    );
  }
}
