import 'package:material_ui/material_ui.dart';
import 'package:music_player/playlist_screen.dart';

final playlists = [
  {"name": "indie", "count": 5},
  {"name": "rock", "count": 6},
  {"name": "jazz", "count": 7},
];

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Your Playlists"),
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Home Screen: Create New Playlist");
            },
            icon: Icon(Icons.add),
          ),
          IconButton(
            onPressed: () {
              debugPrint("Home Screen: Settings");
            },
            icon: Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          final playlist = playlists[index];
          return ListTile(
            leading: CircleAvatar(child: Text("${playlist['count']}")),
            title: Text("${playlist['name']}"),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              // debugPrint("Playlist \"${playlist['name']}\": Screen opened");
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => PlaylistScreen(playlist: playlist),
                ),
              );
            },
            onLongPress: () {
              debugPrint("Playlist \"${playlist['name']}\": Long pressed");
            },
          );
        },
      ),
    );
  }
}
