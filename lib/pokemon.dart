part of 'main.dart';

extension Pokemon on _ReaderState {
  Widget gameTile(String g) {
    final x = a.games[g];
    return tile(
      x['n'],
      '${x['r']}  ·  ${p.count('chapter:$g:')} / ${a.chapters(g).length} chapters',
      'game:$g',
      color: Color(int.parse(x['color'].replaceFirst('#', 'ff'), radix: 16)),
      icon: Icons.sports_esports,
    );
  }

  Widget objectiveTile(String g, String kind, int i) {
    final story = kind == 'chapter';
    final x = (story ? a.chapters(g) : a.tasks(g))[i];
    return tile(
      x['n'],
      '${a.games[g]['n']}  ·  ${story ? x['group'] : 'Objective'} ${story ? i + 1 : x['no']}',
      '$kind:$g:$i',
      icon: story ? Icons.menu_book : Icons.task_alt,
    );
  }

  List<Widget> catalog() {
    final cat = pick('category', 'All');
    final games = a.games.keys.where((g) {
      final x = a.games[g];
      return (cat == 'All' || cat == x['part']) &&
          norm('pokemon${x['n']}${x['r']}').contains(query);
    }).toList();
    return [
      tile('Pokémon tools', 'Moves, items, abilities and natures', 'field'),
      tile('Team builder', 'Compare stats and weaknesses', 'team'),
      search('Game title or region'),
      chips('category', ['All', 'Adventure', 'Spin-offs', 'Classics']),
      if (games.isEmpty) empty(),
      for (final part in ['Adventure', 'Spin-offs', 'Classics'])
        if (games.any((g) => a.games[g]['part'] == part)) ...[
          heading(part),
          for (final g in games.where((g) => a.games[g]['part'] == part))
            gameTile(g),
        ],
    ];
  }

  List<Widget> adventure() {
    final g = game, x = a.games[g], book = a.chapters(g), side = a.tasks(g);
    final next = book.indexed
        .where((e) => !p.done.contains('chapter:$g:${e.$1}'))
        .firstOrNull;
    final matches = book.indexed
        .where((e) => norm('${e.$2['n']} ${e.$2['s']}').contains(query))
        .toList();
    return [
      note("${x['r']}   /   ${x['part']}", color: mint),
      titleText(x['n']),
      note(x['blurb']),
      meter(p.count('chapter:$g:'), book.length, 'chapters complete'),
      if (next != null)
        FilledButton(
          onPressed: () => go('chapter:$g:${next.$1}'),
          child: Text("Continue  ·  ${next.$2['n']}"),
        )
      else
        note('All chapters complete'),
      Wrap(
        spacing: 7,
        children: [
          if (seq(x['decks']).isNotEmpty)
            ActionChip(
              label: const Text('Pokédex'),
              onPressed: () => go('dex:$g'),
            ),
          ActionChip(
            label: const Text('Types'),
            onPressed: () => go('types:$g'),
          ),
          ActionChip(
            label: const Text('Saved'),
            onPressed: () => go('saved:$g'),
          ),
        ],
      ),
      if (side.isNotEmpty)
        tile(
          g == 'la' ? 'Requests' : 'Side missions',
          '${p.count('task:$g:')} / ${side.length} complete',
          'tasks:$g',
          icon: Icons.task_alt,
        ),
      search('Find a chapter, town or boss'),
      if (matches.isEmpty) empty(),
      for (final group in matches.map((e) => e.$2['group']).toSet()) ...[
        heading(group),
        for (final (i, x) in matches)
          if (x['group'] == group) objectiveTile(g, 'chapter', i),
      ],
    ];
  }

  List<Widget> tasks() {
    final g = game, cat = pick('category', 'All');
    final results = a.tasks(g).indexed.where((e) {
      final x = e.$2, done = p.done.contains('task:$g:${e.$1}');
      return (cat == 'All' || (cat == 'Completed') == done) &&
          (query == x['no'] || norm("${x['n']} ${x['info']}").contains(query));
    }).toList();
    return [
      titleText(g == 'la' ? 'Requests' : 'Side missions'),
      search('Number, name, place or reward'),
      chips('category', ['All', 'Open', 'Completed']),
      if (results.isEmpty) empty(),
      for (final (i, _) in results) objectiveTile(g, 'task', i),
    ];
  }

  List<Widget> objective() {
    final g = game,
        i = int.parse(parts.last),
        story = page == 'chapter',
        all = story ? a.chapters(g) : a.tasks(g),
        x = all[i];
    final text = "${x['n']} ${x['s'] ?? ''}".toLowerCase();
    final related = a.species.keys
        .where((id) {
          final String name = a.species[id]['n'];
          return name.length > 3 && text.contains(name.toLowerCase());
        })
        .take(8);
    return [
      note(
        story
            ? "${x['group']}  ·  ${i + 1} of ${all.length}"
            : "${g == 'la' ? 'Request' : 'Side mission'} ${x['no']}",
        color: mint,
      ),
      titleText(x['n']),
      if (story) ...[
        ...steps((x['s'] as String).split(RegExp(r'(?<=[.!?]) (?=[A-ZÉ0-9])'))),
        for (final team in x['teams']) ...[
          heading(team[0]),
          for (final member in team[1])
            if (a.bySpecies[norm(member[0])] case final id?)
              tile(
                member[0],
                'Level ${member[1]}',
                'species:$g:$id',
                leading: thumbnail(g, id),
              )
            else
              note('${member[0]}  ·  Level ${member[1]}'),
        ],
        if (seq(x['teams']).isNotEmpty)
          note('Some teams vary with your starter and edition.'),
      ] else ...[
        for (final e in obj(x['info']).entries) ...[
          heading(e.key),
          note(e.value),
        ],
        note(
          x['tip'] ?? 'Track this objective from the in-game mission log.',
          color: amber,
        ),
      ],
      toggle('Mark complete', 'Completed'),
      if (i + 1 < all.length)
        nextButton("Next  ·  ${all[i + 1]['n']}", '$page:$g:${i + 1}'),
      TextButton(
        onPressed: () => go('game:$g'),
        child: const Text('All chapters'),
      ),
      if (related.isNotEmpty && seq(a.games[g]['decks']).isNotEmpty) ...[
        heading('Related Pokémon'),
        for (final id in related) monTile(g, id),
      ],
    ];
  }

  String typesText(List types) => types.map((t) => a.types['$t']).join('  ·  ');
  Widget thumbnail(String g, String id) => PokemonArt(
    speciesId: id,
    name: a.species[id]['n'],
    formId: a.form(g, id),
    thumbnail: true,
    caught: p.done.contains('species:$g:$id'),
  );

  Widget monTile(String g, String id) {
    final x = a.profile(g, id);
    return tile(
      a.species[id]['n'],
      '#${number(id)}  ·  ${typesText(x['t'])}${a.form(g, id) == '' ? '' : '  ·  ' + x['n']}',
      'species:$g:$id',
      leading: thumbnail(g, id),
    );
  }

  bool matches(String g, String id, String q) =>
      q == '' ||
      id == q ||
      number(id) == q ||
      norm(a.species[id]['n']).contains(q) ||
      (g != '' && norm(a.areas(g, id).join(' ')).contains(q));
  Map<String, String> typeOptions() => {
    for (final k in a.types.keys)
      if (!vintage(game) || k != '18') k: a.types[k],
  };
  List<Widget> pokedex() {
    final g = game, regions = a.regions(g), q = query;
    final ids = seq(
      a.dex['d'][pick('region', regions.first)],
    ).map((id) => '$id').toList();
    final cat = pick('status', 'All'), type = int.tryParse(pick('type'));
    bool caught(String id) => p.done.contains('species:$g:$id');
    final filtered = ids
        .where(
          (id) =>
              (cat == 'All' || (cat == 'Caught') == caught(id)) &&
              (type == null || seq(a.profile(g, id)['t']).contains(type)) &&
              matches(g, id, q),
        )
        .toList();
    int rank(String id) =>
        id == q || number(id) == q || norm(a.species[id]['n']) == q ? 0 : 1;
    if (q != '') filtered.sort((a, b) => rank(a).compareTo(rank(b)));
    return [
      select(
        'Game',
        'edition',
        {
          '': 'National · all games',
          for (final k in a.games.keys)
            if (seq(a.games[k]['decks']).isNotEmpty) k: a.games[k]['n'],
        },
        first: g,
        onChange: (v) {
          game = v;
          filters.clear();
          input.clear();
        },
      ),
      Row(
        children: [
          Expanded(
            child: select('Region', 'region', {
              for (final key in regions) key: a.dex['dexNames'][key],
            }),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: select('Type', 'type', {'': 'All types', ...typeOptions()}),
          ),
        ],
      ),
      search('Name, national number or area'),
      chips('status', ['All', 'Caught', 'Missing']),
      meter(
        ids.where(caught).length,
        ids.length,
        'caught  ·  ${filtered.length} results',
      ),
      if (filtered.isEmpty) empty(),
      for (final id in filtered) Builder(builder: (_) => monTile(g, id)),
    ];
  }

  List<Widget> defense(List types) {
    final groups = a.damage(game, types);
    return [
      if (groups.isEmpty) note('All types deal neutral damage.'),
      for (final n in [4, 2, 0.5, 0.25, 0])
        if (groups.containsKey(n))
          note(
            "$n×    ${groups[n]!.join('  ·  ')}",
            color: n > 1 ? amber : mint,
          ),
    ];
  }

  List<Widget> matchups() {
    final opts = typeOptions(),
        primary = int.parse(pick('one', '11')),
        second = pick('two');
    final strong = opts.keys
        .where((id) => a.effectiveness(game, primary, int.parse(id)) > 1)
        .map((id) => opts[id])
        .join('  ·  ');
    return [
      note('Choose the defending types to check incoming damage.'),
      select('Primary type', 'one', opts, first: '11'),
      select('Secondary type', 'two', {'': 'No second type', ...opts}),
      heading('Damage taken'),
      ...defense([primary, if (second != '') int.parse(second)]),
      heading("${opts['$primary']} attacks"),
      note(
        'Super effective against   ·   ${strong.isEmpty ? 'No single type' : strong}',
      ),
      note(
        vintage(game)
            ? 'Generation III chart for this Kanto edition.'
            : 'Standard matchups before abilities and special rules.',
      ),
    ];
  }

  List<Widget> species() {
    final g = game,
        id = parts.last,
        pokemon = a.species[id],
        form = pick('form', a.form(g, id)),
        x = a.profile(g, id, form);
    final family = a.family(id).toList(), areas = a.areas(g, id);
    final stats = seq(x['s']).cast<int>(),
        moves = seq(x['l']?['${a.games[g]?['vg']}']);
    const labels = ['HP', 'Attack', 'Defense', 'Sp. Atk', 'Sp. Def', 'Speed'];
    return [
      note('National #${number(id)}', color: mint),
      titleText(pokemon['n']),
      PokemonArt(
        speciesId: id,
        name: pokemon['n'],
        formId: form,
        formName: x['n'],
      ),
      if (pokemon['f'] != null) ...[
        select('Form', 'form', {
          '': 'Standard form',
          for (final e in obj(pokemon['f']).entries) e.key: e.value['n'],
        }, first: form),
        note('Forms span multiple games. Catches are tracked per species.'),
      ],
      note(typesText(x['t']), color: amber),
      toggle('Mark as caught', 'Caught'),
      if (g != '') ...[
        heading('Where to find it'),
        if (areas.isEmpty)
          note(
            'No encounter indexed for this title. Check transfers and event availability.',
          ),
        for (final area in areas) note(area),
        if (['lp', 'le'].contains(g) && ['25', '133'].contains(id))
          note('Your partner cannot evolve. Use a separately caught Pokémon.'),
      ] else
        fold('Locations across games', [
          for (final k in a.places.keys)
            if (a.areas(k, id).isNotEmpty)
              tile(
                a.games[k]['n'],
                a.areas(k, id).join(' • '),
                'species:$k:$id',
              ),
        ]),
      ...breeding(id),
      heading('Defensive matchups'),
      ...defense(x['t']),
      note('Abilities and battle rules may change damage.'),
      heading('Base stats'),
      for (final (i, value) in stats.indexed)
        Row(
          children: [
            SizedBox(width: 86, child: note(labels[i])),
            Expanded(child: LinearProgressIndicator(value: value / 255)),
            SizedBox(
              width: 48,
              child: Text('$value', textAlign: TextAlign.end),
            ),
          ],
        ),
      note(
        'Total   ${stats.reduce((a, b) => a + b)}  ·  Modern reference stats',
      ),
      if (seq(x['a']).isNotEmpty && !['la', 'lp', 'le', 'za'].contains(g)) ...[
        heading('Abilities'),
        note(x['a'].join('  ·  ')),
      ],
      if (family.length > 1) ...[
        heading('Evolution family'),
        for (final key in family) evolutionTile(key),
        note('Some branches require a different game or form.'),
      ],
      if (moves.isNotEmpty) ...[
        heading("Moves  ·  ${a.games[g]['n']}"),
        for (final machine in [false, true])
          if (moves.any((m) => (m[0] == 999) == machine))
            fold(machine ? 'Machine moves' : 'Level moves', [
              for (final move in moves)
                if ((move[0] == 999) == machine) moveRow(move),
            ]),
      ] else if (g == '')
        note('Choose a game in the Pokédex for move lists.'),
    ];
  }

  Widget moveRow(List move) {
    final data = a.dex['m']['${move[1]}'];
    final method = switch (move[0]) {
      999 => 'Machine',
      0 => 'Start / evolution',
      _ => 'Lv. ${move[0]}',
    };
    return ListTile(
      onTap: a.field.containsKey('move${move[1]}')
          ? () => go('field:move${move[1]}')
          : null,
      title: Text(data[0]),
      subtitle: Text('$method  ·  ${typesText([data[1]])}'),
    );
  }

  Widget evolutionTile(String id) {
    final x = a.species[id], from = a.species['${x['par']}'];
    return tile(
      from == null ? x['n'] : "${from['n']} → ${x['n']}",
      from == null ? 'First stage' : x['methods']?[game] ?? x['method'] ?? '',
      'species:$game:$id',
      leading: thumbnail(game, id),
    );
  }
}
