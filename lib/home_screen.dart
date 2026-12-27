import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:music_player/playlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final File _file = File('lib/playlists.json');
  List<dynamic> _playlists = [];

  @override
  void initState() {
    super.initState();
    _loadPlaylists();
  }

  Future<void> _loadPlaylists() async {
    if (!await _file.exists()) return;
    final String contents = await _file.readAsString();
    setState(() {
      _playlists = jsonDecode(contents) as List<dynamic>;
    });
  }

  Future<void> _savePlaylists() async {
    const encoder = JsonEncoder.withIndent('  ');
    await _file.writeAsString(encoder.convert(_playlists));
  }

  Future<void> _createPlaylist() async {
    final controller = TextEditingController();

    final String? name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Playlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Playlist name'),
            onSubmitted: (value) {
              // Lets the user press Enter to create it
              Navigator.of(context).pop(value.trim());
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(controller.text.trim());
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    setState(() {
      _playlists.add({"name": name, "count": 0, "songs": []});
    });
    await _savePlaylists();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Your Playlists"),
        actions: [
          IconButton(onPressed: _createPlaylist, icon: const Icon(Icons.add)),
          IconButton(
            onPressed: () {
              debugPrint("Home Screen: Settings");
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _playlists.length,
        itemBuilder: (context, index) {
          final playlist = _playlists[index] as Map<String, dynamic>;
          return ListTile(
            leading: CircleAvatar(child: Text("${playlist['count']}")),
            title: Text("${playlist['name']}"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => PlaylistScreen(
                    playlist: playlist,
                    onSave: _savePlaylists,
                    onDeletePlaylist: () async {
                      _playlists.removeWhere((p) => identical(p, playlist));
                      await _savePlaylists();
                    },
                  ),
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
