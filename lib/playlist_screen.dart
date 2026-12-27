import 'package:material_ui/material_ui.dart';

class PlaylistScreen extends StatelessWidget {
  final Map<String, dynamic> playlist;

  const new({super.key, required this.playlist});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("${playlist['name']}"),
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Playlist \"${playlist['name']}\": Add new songs");
            },
            icon: Icon(Icons.add),
          ),
          IconButton(
            onPressed: () {
              debugPrint("Playlist \"${playlist['name']}\": Settings");
            },
            icon: Icon(Icons.settings),
          ),
        ],
      ),
    );
  }
}
