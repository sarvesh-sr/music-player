import 'package:material_ui/material_ui.dart';
import 'package:music_player/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Music Player',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.green)),
      home: HomeScreen(),
    );
  }
}
