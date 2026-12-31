part of 'main.dart';

extension Profile on _ReaderState {
  Widget recordTile(String id) {
    if (a.rise.containsKey(id)) return riseTile(id);
    final bits = id.split(':');
    if (bits.first == 'z') return zTile(bits[1], bits.last);
    if (bits.first == 'species') return monTile(bits[1], bits.last);
    return objectiveTile(bits[1], bits.first, int.parse(bits.last));
  }

  Future<void> editEntry() async {
    var text = p.notes[path] ?? '';
    var starred = p.favorites.contains(path);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Personal notes'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Favorite'),
                  value: starred,
                  onChanged: (v) => refresh(() => starred = v!),
                ),
                TextFormField(
                  initialValue: text,
                  onChanged: (s) => text = s,
                  maxLength: 2000,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'What should you remember?',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true || !mounted) return;
    change(() {
      if (starred) {
        p.favorites.add(path);
      } else {
        p.favorites.remove(path);
      }
      if (text.trim().isEmpty) {
        p.notes.remove(path);
      } else {
        p.notes[path] = text.trim();
      }
    });
    await save();
  }

  Future<void> newProfile() async {
    var name = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New profile'),
        content: TextField(
          maxLength: 40,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Player name'),
          onChanged: (v) => name = v.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    if (result.isEmpty ||
        p.profiles.containsKey(result) ||
        p.player == result) {
      change(() => feedback = 'Enter a unique player name.');
      return;
    }
    change(() {
      p.switchPlayer(a, result);
      feedback = null;
    });
    await save();
  }

  Future<void> backup(bool write) async {
    if (busy != null) return;
    change(() {
      busy = 'backup';
      feedback = null;
    });
    try {
      final value = await _channel.invokeMethod<String>(
        write ? 'export' : 'import',
        write ? p.exportProfile() : null,
      );
      if (value == null || !mounted) return;
      if (write) {
        feedback = 'Profile saved to the selected file.';
      } else {
        p.importProfile(a, value);
        feedback = 'Opened ${p.player}. Previous profiles are still available.';
        await save();
      }
    } catch (_) {
      feedback =
          'Could not process this file. Choose a valid Game Atlas JSON backup and check storage.';
    } finally {
      if (mounted) change(() => busy = null);
    }
  }

  Widget percentage(String name, int completed, int all, String route) {
    final percent = all == 0 ? 0 : 100 * completed / all;
    return tile(
      name,
      '${percent.toStringAsFixed(1)}% · $completed / $all',
      route,
      icon: Icons.pie_chart_outline,
    );
  }

  List<Widget> profileView() => [
    titleText(p.player),
    note(
      '${p.saved.length} bookmarks · ${p.favorites.length} favorites · ${p.notes.length} notes',
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Light theme'),
      value: p.light,
      onChanged: (v) {
        change(() => p.light = v);
        lightMode.value = v;
        save();
      },
    ),
    Wrap(
      spacing: 8,
      children: [
        for (final name in p.profiles.keys)
          ActionChip(
            label: Text('Switch to $name'),
            onPressed: () {
              change(() {
                p.switchPlayer(a, name);
                feedback = null;
              });
              save();
            },
          ),
        ActionChip(label: const Text('New profile'), onPressed: newProfile),
      ],
    ),
    heading('Profile backup'),
    note(
      'Export the active profile, including private notes. Import opens a separate profile. Keep the file somewhere safe.',
    ),
    Wrap(
      spacing: 8,
      children: [
        FilledButton.tonal(
          onPressed: busy == null ? () => backup(true) : null,
          child: const Text('Export JSON'),
        ),
        FilledButton.tonal(
          onPressed: busy == null ? () => backup(false) : null,
          child: const Text('Import JSON'),
        ),
      ],
    ),
    if (feedback != null) note(feedback!, color: amber),
    if (p.recent.isNotEmpty) ...[
      heading('Recently viewed'),
      for (final id in p.recent) recordTile(id),
    ],
    heading('Guide completion'),
    percentage(
      'Rise and Sunbreak · Quests',
      p.count('q'),
      a.rise.keys.where((k) => k.startsWith('q')).length,
      'rise',
    ),
    percentage(
      'National Pokédex',
      p.count('species::'),
      a.species.length,
      'dex',
    ),
    for (final g in a.zelda.keys)
      percentage(
        zeldaTitles[g]!,
        obj(a.zelda[g]).keys.where((id) => p.done.contains('z:$g:$id')).length,
        a.zelda[g].length,
        'zelda:$g',
      ),
    for (final g in a.games.keys)
      if (a.chapters(g).isNotEmpty)
        percentage(
          '${a.games[g]["n"]} · Objectives',
          p.count('chapter:$g:') + p.count('task:$g:'),
          a.chapters(g).length + a.tasks(g).length,
          'game:$g',
        ),
    nextButton('Manage offline storage', 'packs'),
  ];
}
