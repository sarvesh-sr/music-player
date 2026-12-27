import 'package:material_ui/material_ui.dart';

class PlaylistScreen extends StatefulWidget {
  final Map<String, dynamic> playlist;
  final Future<void> Function()? onSave;

  const PlaylistScreen({
    super.key,
    required this.playlist,
    this.onSave,
  });

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  @override
  Widget build(BuildContext context) {
    final songs = widget.playlist['songs'] as List<dynamic>;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("${widget.playlist['name']}"),
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Playlist \"${widget.playlist['name']}\": Add new songs");
            },
            icon: const Icon(Icons.add),
          ),
          IconButton(
            onPressed: () {
              debugPrint("Playlist \"${widget.playlist['name']}\": Settings");
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: songs.isEmpty
          ? const Center(child: Text("No songs in this playlist yet"))
          : ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index] as Map<String, dynamic>;
                return ListTile(
                  leading: CircleAvatar(child: Text("${song['album_art']}")),
                  title: Text("${song['name']}"),
                  subtitle: Text("${song['artist']} • ${song['album']}"),
                  trailing: IconButton(
                    onPressed: () => _openSongMenu(song, index),
                    icon: const Icon(Icons.more_vert),
                  ),
                  onTap: () {
                    debugPrint("Playing: ${song['name']} by ${song['artist']}");
                  },
                  onLongPress: () {
                    debugPrint("Song \"${song['name']}\": Long pressed");
                  },
                );
              },
            ),
    );
  }

  /// Opens the menu dialog for a song.
  void _openSongMenu(Map<String, dynamic> song, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("${song['name']}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text("Edit metadata"),
                onTap: () {
                  Navigator.pop(context);
                  _editSongMetadata(song);
                },
              ),
              ListTile(
                leading: const Icon(Icons.remove_circle_outline),
                title: const Text("Remove from playlist"),
                onTap: () {
                  Navigator.pop(context);
                  _removeFromPlaylist(index);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text("Delete from device"),
                onTap: () {
                  Navigator.pop(context);
                  _deleteFromDevice(song);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Opens a dialog to edit the song's name, artist, and album.
  void _editSongMetadata(Map<String, dynamic> song) {
    showDialog(
      context: context,
      builder: (context) => _EditSongDialog(
        song: song,
        onSaved: _onSongChanged,
      ),
    );
  }

  /// Removes the song at [index] from the playlist (in memory + JSON).
  void _removeFromPlaylist(int index) {
    final songs = widget.playlist['songs'] as List<dynamic>;
    final songName = "${songs[index]['name']}";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Remove from playlist?"),
          content: Text("Remove \"$songName\" from this playlist?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  songs.removeAt(index);
                });
                Navigator.pop(context);
                _onSongChanged();
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  /// "Delete from device" — just a debug print for now (no real audio/files).
  void _deleteFromDevice(Map<String, dynamic> song) {
    debugPrint("Delete from device: ${song['name']} by ${song['artist']}");
  }

  /// Rebuilds the UI and persists changes to the JSON file.
  void _onSongChanged() {
    setState(() {});
    if (widget.onSave != null) {
      widget.onSave!();
    }
  }
}

/// Dialog for editing a song's metadata.
class _EditSongDialog extends StatefulWidget {
  final Map<String, dynamic> song;
  final VoidCallback onSaved;

  const _EditSongDialog({
    required this.song,
    required this.onSaved,
  });

  @override
  State<_EditSongDialog> createState() => _EditSongDialogState();
}

class _EditSongDialogState extends State<_EditSongDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _artistController;
  late final TextEditingController _albumController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: "${widget.song['name']}");
    _artistController = TextEditingController(text: "${widget.song['artist']}");
    _albumController = TextEditingController(text: "${widget.song['album']}");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _artistController.dispose();
    _albumController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Edit song"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextField(
            controller: _artistController,
            decoration: const InputDecoration(labelText: 'Artist'),
          ),
          TextField(
            controller: _albumController,
            decoration: const InputDecoration(labelText: 'Album'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.song['name'] = _nameController.text.trim();
            widget.song['artist'] = _artistController.text.trim();
            widget.song['album'] = _albumController.text.trim();
            widget.onSaved();
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
