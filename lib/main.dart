import 'package:material_ui/material_ui.dart';
import 'package:music_player/home_screen.dart';
import 'package:music_player/mini_player.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: HomeScreen(),
      builder: (context, child) {
        return Column(
          children: [
            Expanded(child: child ?? const SizedBox.shrink()),
            MiniPlayer(
              title: "Some Song",
              artist: "Some Artist",
              onPrevious: () {
                debugPrint('Previous song');
              },
              onNext: () {
                debugPrint('Next song');
              },
            ),
          ],
        );
      },
    );
  }
}
