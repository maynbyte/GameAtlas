part of 'main.dart';

extension Library on _ReaderState {
  Widget banner(String image, String title, String subtitle, String next) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Material(
        color: panel,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => go(next),
          child: Column(
            children: [
              Ink(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/$image.webp'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Ink(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xee08131e), Color(0x2208131e)],
                    ),
                  ),
                  child: Container(
                    alignment: Alignment.bottomLeft,
                    padding: const EdgeInsets.all(18),
                    constraints: const BoxConstraints(minHeight: 142),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(color: Colors.white),
                      child: titleText(title),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 5, 12, 5),
                child: Row(
                  children: [
                    Expanded(child: note(subtitle)),
                    Icon(Icons.arrow_forward, color: mint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> library() {
    final q = query;
    final hits = <Widget>[];
    if (q.isNotEmpty) {
      for (final e in p.notes.entries.where((e) => norm(e.value).contains(q)))
        hits.add(recordTile(e.key));
      for (final id
          in a.gear.keys.where((k) => norm(a.gear[k]['n']).contains(q)).take(6))
        hits.add(gearTile(id));
      for (final id
          in a.field.keys
              .where(
                (k) =>
                    a.field[k]['n'] != null &&
                    norm(a.field[k]['n']).contains(q),
              )
              .take(6)) {
        hits.add(tile(a.field[id]['n'], a.field[id]['group'], 'field:$id'));
      }
      for (final g in zeldaTitles.keys) {
        if (norm('The Legend of Zelda ${zeldaTitles[g]} $g').contains(q))
          hits.add(zeldaTile(g));
        for (final k in obj(
          a.zelda[g],
        ).keys.where((id) => norm(a.zelda[g][id]['n']).contains(q)).take(12)) {
          hits.add(zTile(g, k));
        }
      }
      if ('monsterhunterrisesunbreak'.contains(q))
        hits.add(tile('Monster Hunter Rise', 'Field guide', 'rise'));
      if ('pokemon'.contains(q))
        hits.add(tile('Pokémon', 'All guides', 'catalog'));
      for (final g in a.games.keys) {
        final x = a.games[g];
        if (norm('pokemon${x['n']}${x['r']}').contains(q))
          hits.add(gameTile(g));
      }
      for (final id
          in a.species.keys.where((id) => matches('', id, q)).take(18)) {
        hits.add(monTile('', id));
      }
      if (q.length >= 3) {
        for (final g in a.games.keys) {
          for (final kind in ['chapter', 'task']) {
            final list = kind == 'chapter' ? a.chapters(g) : a.tasks(g);
            for (final (i, x) in list.indexed) {
              if (norm(x['n']).contains(q)) hits.add(objectiveTile(g, kind, i));
            }
          }
        }
      }
      for (final k in a.findRise(q, a.rise.keys).take(30)) {
        hits.add(riseTile(k));
      }
    }
    return [
      titleText('Game library'),
      search('Guides, moves, gear or notes'),
      if (q.isNotEmpty) ...[
        if (hits.isEmpty) empty(),
        ...hits,
      ] else ...[
        if (p.last != '') ...[heading('Jump back in'), gameTile(p.last)],
        heading('Collections'),
        banner(
          'sky',
          'Monster Hunter\nRise',
          '${p.count('q')} / 701 quests  ·  Sunbreak included',
          'rise',
        ),
        banner(
          'meadow',
          'Pokémon',
          '${a.games.length} guides  ·  1,025 species',
          'catalog',
        ),
        heading('The Legend of Zelda'),
        for (final g in zeldaTitles.keys) zeldaTile(g),
        tile(
          'Wiki manager',
          'Download, update or remove optional packs',
          'packs',
          icon: Icons.download_outlined,
        ),
        tile(
          p.player,
          'Progress, profiles and backups',
          'profile',
          icon: Icons.account_circle_outlined,
        ),
        heading('Quick access'),
        tile(
          'Type matchups',
          'Weaknesses and resistances',
          'types',
          icon: Icons.shield_outlined,
        ),
        tile(
          'National Pokédex',
          'Search every species',
          'dex',
          icon: Icons.catching_pokemon,
        ),
        tile(
          'Saved entries',
          '${p.saved.length} bookmarks',
          'saved',
          icon: Icons.bookmark_outline,
        ),
      ],
    ];
  }

  List<Widget> saved() {
    final items = p.saved.toList().reversed.where(
      (k) => game == '' || k.split(':').elementAtOrNull(1) == game,
    );
    return [
      if (game == '' && p.favorites.isNotEmpty) ...[
        heading('Favorites'),
        for (final key in p.favorites) recordTile(key),
      ],
      if (game == '' && p.notes.isNotEmpty) ...[
        heading('Notes'),
        for (final key in p.notes.keys) ...[
          recordTile(key),
          note(p.notes[key]!),
        ],
      ],
      for (final key in items.where((k) => k.startsWith('z:')))
        zTile(key.split(':')[1], key.split(':').last),
      if (items.isEmpty) note('Tap the bookmark in a guide to save it here.'),
      if (game == '' && items.any(a.rise.containsKey)) ...[
        heading('Monster Hunter Rise'),
        for (final k in items.where(a.rise.containsKey)) riseTile(k),
      ],
      for (final g in ['', ...a.games.keys])
        if (items.any((k) => k.split(':').elementAtOrNull(1) == g)) ...[
          heading(g == '' ? 'National Pokédex' : a.games[g]['n']),
          for (final k in items.where(
            (k) => k.split(':').elementAtOrNull(1) == g,
          ))
            if (k.startsWith('species:'))
              monTile(g, k.split(':').last)
            else
              objectiveTile(
                g,
                k.split(':').first,
                int.parse(k.split(':').last),
              ),
        ],
    ];
  }

  List<Widget> about() => [
    titleText('Game Atlas'),
    note('3.8  ·  Unofficial offline companion', color: mint),
    heading('On this device'),
    note(
      'Bookmarks, caught lists and completed objectives are stored locally. Each edition and the National Pokédex have separate records. Nothing syncs with the games. Uninstalling or clearing app data erases your progress.',
    ),
    heading('Using the guides'),
    note(
      'Adventure routes include selected battles and expansions. Other games have short guides. Some activities require downloads, events, subscriptions or trades. Regional lists may include version exclusives. Check availability in your edition.',
    ),
    heading('References and credits'),
    note(
      'PokéAPI supplied species, moves, type data and official artwork. Pokémon artwork © The Pokémon Company. Encounter and guide references include Serebii, Pokémon Database and Nintendo Life. Monster Hunter references include MHRice and Capcom. Zelda data from Hyrule Compendium API V3 and ZeldaMods Object Map. Map plots show approximate positions.',
    ),
    tile('Rise sources and coverage', 'Guide information', 'gabout'),
    note(
      'This independent fan guide is unaffiliated with Capcom, Nintendo, Game Freak or Creatures. Names and marks belong to their respective owners.',
    ),
  ];
}
