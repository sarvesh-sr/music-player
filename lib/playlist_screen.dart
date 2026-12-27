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
  final Future<void> Function()? onDeletePlaylist;

  const PlaylistScreen({
    super.key,
    required this.playlist,
    this.onSave,
    this.onDeletePlaylist,
  });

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
            onPressed: () => _openPlaylistMenu(),
            icon: const Icon(Icons.more_vert),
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

  /// Single modal dialog with all playlist-level actions.
  void _openPlaylistMenu() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Playlist'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.sort),
                title: const Text('Group by'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  _openGroupByMenu();
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Add new songs'),
                onTap: () {
                  Navigator.pop(context);
                  debugPrint(
                    "Playlist \"${widget.playlist['name']}\": Add new songs",
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit name'),
                onTap: () {
                  Navigator.pop(context);
                  _editPlaylistName();
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.clear_all),
                title: const Text('Clear playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _clearPlaylist();
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _deletePlaylist();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Modal dialog for choosing the grouping mode.
  void _openGroupByMenu() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Group by'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.view_list),
                title: const Text('None'),
                trailing: _groupMode == _GroupBy.none
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _groupMode = _GroupBy.none);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.album),
                title: const Text('Album'),
                trailing: _groupMode == _GroupBy.album
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _groupMode = _GroupBy.album);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Artist'),
                trailing: _groupMode == _GroupBy.artist
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _groupMode = _GroupBy.artist);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Album Artist'),
                trailing: _groupMode == _GroupBy.albumArtist
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _groupMode = _GroupBy.albumArtist);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('Folder'),
                trailing: _groupMode == _GroupBy.folder
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _groupMode = _GroupBy.folder);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Modal dialog for a single song's actions.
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
                title: const Text('Edit metadata'),
                onTap: () {
                  Navigator.pop(context);
                  _editSongMetadata(song);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.remove_circle_outline),
                title: const Text('Remove from playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _removeFromPlaylist(song);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete from device'),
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

  /// Modal dialog to edit a song's metadata.
  void _editSongMetadata(Map<String, dynamic> song) {
    showDialog(
      context: context,
      builder: (context) =>
          _EditSongDialog(song: song, onSaved: _onSongChanged),
    );
  }

  /// Confirmation dialog to remove a song from the playlist.
  void _removeFromPlaylist(Map<String, dynamic> song) {
    final songName = "${song['name']}";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove from playlist?'),
          content: Text('Remove "$songName" from this playlist?'),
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

  /// Modal dialog to rename the playlist.
  Future<void> _editPlaylistName() async {
    final controller = TextEditingController(
      text: "${widget.playlist['name']}",
    );

    final String? name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit playlist name'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Playlist name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    setState(() {
      widget.playlist['name'] = name;
    });
    _onSongChanged();
  }

  /// Confirmation dialog to clear all songs from the playlist.
  Future<void> _clearPlaylist() async {
    final songs = widget.playlist['songs'] as List<dynamic>;
    if (songs.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear playlist?'),
          content: Text(
            'Remove all ${songs.length} songs from '
            '"${widget.playlist['name']}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      songs.clear();
    });
    _onSongChanged();
  }

  /// Confirmation dialog to delete the playlist entry from JSON.
  Future<void> _deletePlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete playlist?'),
          content: Text(
            'Delete "${widget.playlist['name']}"? '
            'Songs on the device are not affected.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await widget.onDeletePlaylist?.call();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _onSongChanged() {
    setState(() {});
    if (widget.onSave != null) {
      widget.onSave!();
    }
  }
}

/// Modal dialog for editing a song's metadata.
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
      title: const Text('Edit song'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _artistController,
            decoration: const InputDecoration(labelText: 'Artist'),
          ),
          const SizedBox(height: 12),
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
