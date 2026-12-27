import 'package:material_ui/material_ui.dart';

enum _GroupBy { none, album, artist, albumArtist, folder }

class _SongSection {
  final String groupName;
  final List<Map<String, dynamic>> songs;

  _SongSection(this.groupName, this.songs);
}

class PlaylistScreen extends StatefulWidget {
  final Map<String, dynamic> playlist;
  final Future<void> Function()? onSave;

  const PlaylistScreen({super.key, required this.playlist, this.onSave});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  _GroupBy _groupMode = _GroupBy.none;

  List<_SongSection> _buildSections() {
    switch (_groupMode) {
      case _GroupBy.none:
        final songs = (widget.playlist['songs'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        return [_SongSection('', songs)];
      case _GroupBy.album:
        return _groupSongs(
          (song) => song['album'] as String? ?? 'Unknown Album',
        );
      case _GroupBy.artist:
        return _groupSongs(
          (song) => song['artist'] as String? ?? 'Unknown Artist',
        );
      case _GroupBy.albumArtist:
        return _groupSongs(
          (song) =>
              (song['album_artist'] ?? song['artist']) as String? ??
              'Unknown Artist',
        );
      case _GroupBy.folder:
        return _groupSongs(
          (song) => song['folder'] as String? ?? 'Unknown Folder',
        );
    }
  }

  List<_SongSection> _groupSongs(String Function(Map<String, dynamic>) keyOf) {
    final songs = widget.playlist['songs'] as List<dynamic>;
    final Map<String, List<Map<String, dynamic>>> groups = {};
    for (final song in songs) {
      final s = song as Map<String, dynamic>;
      final key = keyOf(s);
      groups.putIfAbsent(key, () => []).add(s);
    }
    return groups.entries.map((e) => _SongSection(e.key, e.value)).toList();
  }

  Widget _buildSongTile(Map<String, dynamic> song) {
    return ListTile(
      leading: CircleAvatar(child: Text("${song['album_art']}")),
      title: Text("${song['name']}"),
      subtitle: Text("${song['artist']} • ${song['album']}"),
      trailing: IconButton(
        onPressed: () => _openSongMenu(song),
        icon: const Icon(Icons.more_vert),
      ),
      onTap: () {
        debugPrint("Playing: ${song['name']} by ${song['artist']}");
      },
      onLongPress: () {
        debugPrint("Song \"${song['name']}\": Long pressed");
      },
    );
  }

  Widget _buildSectionHeader(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        name,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = _buildSections();
    final hasSongs = sections.any((s) => s.songs.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("${widget.playlist['name']}"),
        actions: [
          IconButton(
            onPressed: () {
              debugPrint(
                "Playlist \"${widget.playlist['name']}\": Add new songs",
              );
            },
            icon: const Icon(Icons.add),
          ),
          PopupMenuButton<_GroupBy>(
            initialValue: _groupMode,
            onSelected: (value) => setState(() => _groupMode = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: _GroupBy.none, child: Text('None')),
              const PopupMenuItem(value: _GroupBy.album, child: Text('Album')),
              const PopupMenuItem(
                value: _GroupBy.artist,
                child: Text('Artist'),
              ),
              const PopupMenuItem(
                value: _GroupBy.albumArtist,
                child: Text('Album Artist'),
              ),
              const PopupMenuItem(
                value: _GroupBy.folder,
                child: Text('Folder'),
              ),
            ],
          ),
        ],
      ),
      body: !hasSongs
          ? const Center(child: Text("No songs in this playlist yet"))
          : CustomScrollView(
              slivers: [
                for (final section in sections)
                  SliverList(
                    delegate: SliverChildListDelegate([
                      if (section.groupName.isNotEmpty)
                        _buildSectionHeader(section.groupName),
                      ...section.songs.map(_buildSongTile),
                    ]),
                  ),
              ],
            ),
    );
  }

  void _openSongMenu(Map<String, dynamic> song) {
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
                  _removeFromPlaylist(song);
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

  void _editSongMetadata(Map<String, dynamic> song) {
    showDialog(
      context: context,
      builder: (context) =>
          _EditSongDialog(song: song, onSaved: _onSongChanged),
    );
  }

  void _removeFromPlaylist(Map<String, dynamic> song) {
    final songName = "${song['name']}";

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
                  widget.playlist['songs'].removeWhere(
                    (s) => identical(s, song),
                  );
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

  void _deleteFromDevice(Map<String, dynamic> song) {
    debugPrint("Delete from device: ${song['name']} by ${song['artist']}");
  }

  void _onSongChanged() {
    setState(() {});
    if (widget.onSave != null) {
      widget.onSave!();
    }
  }
}

class _EditSongDialog extends StatefulWidget {
  final Map<String, dynamic> song;
  final VoidCallback onSaved;

  const _EditSongDialog({required this.song, required this.onSaved});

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
