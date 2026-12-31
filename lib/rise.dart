part of 'main.dart';

const _boards = {
  'quests': 'Quests',
  'monsters': 'Monsters',
  'items': 'Items',
  'locations': 'Locations',
  'buddies': 'Palico & buddies',
  'guides': 'Guides',
  'weapons': 'Weapons',
  'saved': 'Saved entries',
  'cleared': 'Quest log',
  'search': 'Search the guide',
};
const _icons = {
  'quests': Icons.assignment_outlined,
  'monsters': Icons.pets,
  'items': Icons.science_outlined,
  'locations': Icons.map_outlined,
  'buddies': Icons.cruelty_free,
  'guides': Icons.menu_book,
  'weapons': Icons.sports_martial_arts,
};
const _ranks = ['LR', 'HR', 'MR', 'AQ'];
String boardTitle(String group) => _boards[group]!;
Map<String, String> choices(String title, Iterable<String> items) => {
  '': title,
  for (final value in items) value: value,
};

extension Rise on _ReaderState {
  Widget riseTile(String key, [String? description]) {
    final x = a.rise[key];
    if (x == null) return const SizedBox.shrink();
    return tile(
      x['n'],
      description ?? x['subtitle'],
      key,
      icon: _icons[x['group']] ?? Icons.menu_book,
      color: amber,
    );
  }

  List<Widget> links(String title, Iterable keys) =>
      keys.isEmpty ? [] : [heading(title), for (final k in keys) riseTile(k)];
  List<Widget> hunter() => [
    titleText('Hunter’s field guide'),
    meter(p.count('q'), 701, 'quests cleared'),
    tile(
      'Search the guide',
      'Quests, monsters, materials and more',
      'board:search',
      icon: Icons.search,
    ),
    Wrap(
      spacing: 8,
      children: [
        for (final group in ['cleared', 'saved'])
          ActionChip(
            label: Text(boardTitle(group)),
            onPressed: () => go('board:$group'),
          ),
      ],
    ),
    tile(
      'Smithy',
      'Equipment, upgrades and armor sets',
      'forge',
      icon: Icons.handyman_outlined,
    ),
    heading('Explore'),
    for (final e in _icons.entries)
      tile(
        boardTitle(e.key),
        const {
          'quests': 'Rise and Sunbreak  ·  85 requests',
          'monsters': 'Hitzones and drops',
          'items': 'Crafting, sources and uses',
          'locations': 'Gathering points and camps',
          'buddies': 'Skills, training and unlocks',
          'guides': 'Progression, essentials and reference',
          'weapons': '14 introductions',
        }[e.key]!,
        'board:${e.key}',
        icon: e.value,
        color: amber,
      ),
    ...links('Recently viewed', p.recent.where(a.rise.containsKey).take(5)),
    ...links('Hunter essentials', [
      'gstart',
      'gpath',
      'gcat',
      'gcapture',
      'gabout',
    ]),
  ];
  bool onBoard(String k) {
    final x = a.rise[k], cat = pick('cat', 'All'), group = x['group'];
    switch (game) {
      case 'cleared':
        return group == 'quests' && p.done.contains(k);
      case 'saved':
      case 'search':
        return (game != 'saved' || p.saved.contains(k)) &&
            (cat == 'All' || cat == boardTitle(group));
      case 'guides':
        if (group != 'weapons' && group != 'guides') return false;
      default:
        if (group != game) return false;
    }
    if (cat != 'All' && x['c'] != cat) {
      final match = switch (cat) {
        'Large' => k.startsWith('m'),
        'Small' => k.startsWith('s'),
        'Rise' => x['base'] == true,
        'Sunbreak only' => x['base'] == false,
        'Apex' => x['n'].startsWith('Apex'),
        'Craftable' => x['make'] != null,
        _ => false,
      };
      if (!match) return false;
    }
    if (game != 'quests') return true;
    if (pick('game') != '' && x['base'] != (pick('game') == 'Rise'))
      return false;
    if (pick('rank') != '' && pick('rank') != "${x['r']}★") return false;
    return switch (pick('kind')) {
      'Cleared' => p.done.contains(k),
      'Uncleared' => !p.done.contains(k),
      'Milestones' => x['milestone'] == true,
      'Rampage' => x['ramp'] == true,
      'Capture' => x['o'].startsWith('Capture'),
      'Delivery' => x['o'].startsWith('Deliver'),
      _ => true,
    };
  }

  List<Widget> board() {
    final cats = switch (game) {
      'quests' => [
        'Village',
        'Hub',
        'Request',
        'Event',
        'Arena',
        'Challenge',
        'Training',
        'Master',
        'Story',
        'Follower',
        'Survey',
        'Anomaly',
      ],
      'monsters' => [
        'Large',
        'Small',
        'Rise',
        'Sunbreak only',
        'Elder Dragon',
        'Apex',
      ],
      'items' => [
        'Craftable',
        ...a.rise.values
            .where((x) => x['group'] == 'items')
            .map<String>((x) => x['c'])
            .toSet(),
      ],
      'guides' => [
        'Essentials',
        'Progression',
        'Sunbreak',
        'Weapons',
        'Reference',
      ],
      'search' || 'saved' => _icons.keys.map(boardTitle).toList(),
      _ => <String>[],
    };
    final ids = a.findRise(query, a.rise.keys.where(onBoard));
    if (query == '' && ['items', 'monsters'].contains(game))
      ids.sort((u, v) => a.names[u]!.compareTo(a.names[v]!));
    return [
      search('Search ${boardTitle(game).toLowerCase()}'),
      if (cats.isNotEmpty) chips('cat', ['All', ...cats]),
      if (game == 'quests') ...[
        Row(
          children: [
            Expanded(
              child: select(
                'Game',
                'game',
                choices('All games', ['Rise', 'Sunbreak']),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: select(
                'Tier',
                'rank',
                choices(
                  'All tiers',
                  a.rise.values
                      .where((x) => x['r'] != null)
                      .map((x) => "${x['r']}★"),
                ),
              ),
            ),
          ],
        ),
        select(
          'Type',
          'kind',
          choices('All types', [
            'Uncleared',
            'Cleared',
            'Milestones',
            'Rampage',
            'Capture',
            'Delivery',
          ]),
        ),
      ],
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          note('${ids.length} entries'),
          TextButton(
            onPressed: () => change(() {
              input.clear();
              filters.clear();
            }),
            child: const Text('Reset'),
          ),
        ],
      ),
      if (ids.isEmpty) empty(),
      for (final key in ids) Builder(builder: (_) => riseTile(key)),
    ];
  }

  List<Widget> riseDetail() {
    final Json x = a.rise[path];
    return [
      note(
        "${x['subtitle']}${x['base'] == false ? '  ·  Sunbreak' : ''}",
        color: amber,
      ),
      titleText(x['n']),
      ...switch (x['group']) {
        'quests' => quest(x),
        'monsters' => monster(x),
        'items' => item(x),
        'locations' => location(x),
        _ => [
          for (final s in x['sections']) ...[
            heading(s[0]),
            note(s[1], color: bodyInk),
          ],
          ...links('Related entries', x['links']),
        ],
      },
    ];
  }

  List<Widget> quest(Json x) {
    final request = path.startsWith('r');
    return [
      note(x['o'], color: bodyInk),
      if (request)
        note("Requested by ${x['who']}\nReward  ·  ${x['win']}")
      else ...[
        riseTile(
          a.locations[x['p']]!,
          x['req'] == '' ? 'View location' : x['req'],
        ),
        if (x['ramp'] != true && x['t'] != '0')
          note("${x['t']} min  ·  ${x['f']} faints  ·  ${x['z']}"),
        if (seq(x['times']).isNotEmpty)
          note(
            "Arena  ·  ${[for (final (i, time) in seq(x['times']).indexed) '${'SAB'[i]} $time'].join('  ·  ')}",
          ),
        if (seq(x['m']).isNotEmpty)
          heading(
            x['ramp'] == true
                ? 'Wave leaders'
                : x['alt'] == true
                ? 'Choose one target'
                : 'Targets',
          ),
        for (final m in x['m'])
          riseTile(
            m[0],
            [
              if (m[1] != 'Initial' && m[1] != '') m[1],
              for (final z in m[2]) 'Area ${z[0]} (${z[1]})',
            ].join('  ·  '),
          ),
      ],
      toggle('Mark as cleared', 'Cleared'),
      heading('Walkthrough'),
      ...steps(x['steps']),
      if (seq(x['i']).isNotEmpty) heading('Required items'),
      for (final it in x['i'])
        if (request) riseTile(it[0], '×${it[1]}') else riseTile(it),
      if (request) ...links('Related monsters', x['m']),
      if (seq(x['d']).isNotEmpty) heading('Quest reward rolls'),
      for (final d in seq(x['d']))
        riseTile(d[0], '${d[3]}  ·  ×${d[1]}  ·  ${d[2]}'),
      ...links('See also', x['related']),
    ];
  }

  List<Widget> monster(Json x) {
    const labels = [
      'Part',
      'Cut',
      'Blunt',
      'Shot',
      'Fire',
      'Water',
      'Ice',
      'Thunder',
      'Dragon',
    ];
    final zones = seq(x['z']), drops = obj(x['d']);
    final capture = drops.values.any(
      (r) => seq(r).any((d) => d[1] == 'Capture'),
    );
    final rows = drops.isEmpty
        ? []
        : seq(drops[pick('rank', drops.keys.first)]);
    final best = [
      if (zones.isNotEmpty)
        for (int i = 1; i < labels.length; i++)
          zones.reduce((u, v) => u[i] >= v[i] ? u : v),
    ];
    final maxElement = [
      0,
      for (int i = 4; i <= best.length; i++) best[i - 1][i] as int,
    ].reduce((u, v) => u > v ? u : v);
    return [
      if (x['tip'] != null) note(x['tip'], color: bodyInk),
      if (path.startsWith('m'))
        note(capture ? 'Capturable on ordinary hunts' : 'No capture rewards'),
      if (zones.isNotEmpty) ...[
        heading('Where to aim'),
        select('Compare damage type', 'zone', {
          for (var i = 1; i < labels.length; i++) '$i': labels[i],
        }),
        note(
          'Best target · ${best[int.parse(pick("zone", "1")) - 1][0]} · ${best[int.parse(pick("zone", "1")) - 1][int.parse(pick("zone", "1"))]}',
        ),
        for (int i = 1; i <= 3; i++) note('${labels[i]}  ·  ${best[i - 1][0]}'),
        note(
          maxElement == 0
              ? 'No elemental weakness'
              : "Highest elemental value  ·  ${[for (int i = 4; i <= best.length; i++)
                  if (best[i - 1][i] == maxElement) labels[i]].join(' / ')} $maxElement",
          color: mint,
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            horizontalMargin: 8,
            columnSpacing: 17,
            columns: [
              for (final label in labels) DataColumn(label: Text(label)),
            ],
            rows: [
              for (final z in zones)
                DataRow(
                  cells: [
                    for (final (i, v) in seq(z).indexed)
                      DataCell(
                        Text(
                          '$v',
                          style: TextStyle(
                            color: i > 0 && v > 0 && v == best[i - 1][i]
                                ? mint
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        note('Swipe across the table to compare hitzones.'),
      ],
      if (drops.isNotEmpty) ...[
        heading('Materials and drop rates'),
        chips('rank', drops.keys),
        note('LR · Low   HR · High   MR · Master   AQ · Anomaly'),
        for (final method in rows.map((d) => d[1]).toSet())
          fold(method, [
            for (final d in rows)
              if (d[1] == method) riseTile(d[0], '×${d[2]}  ·  ${d[3]}'),
          ]),
      ],
      ...links('Related quests', a.related[path] ?? []),
    ];
  }

  List<Widget> item(Json x) {
    final drops = a.sources[path] ?? [], rewards = a.rewards[path] ?? [];
    final ranks = drops.map<String>((d) => d[1]).toSet().toList()
      ..sort((u, v) => _ranks.indexOf(u).compareTo(_ranks.indexOf(v)));
    final rows = drops.where((d) => d[1] == pick('rank', ranks.first)).toList()
      ..sort((u, v) => rate(v).compareTo(rate(u)));
    final investigations = obj(x['inv']);
    final other = seq(x['src']).where(
      (k) =>
          a.rise.containsKey(k) &&
          !investigations.containsKey(k) &&
          !drops.any((d) => d[0] == k),
    );
    final sources = [
      if (x['buy'] != null)
        "Market  ·  ${x['buy'][0]}  ·  ${x['buy'][1].replaceAll('Village 0★ Hub 0★', 'Starting stock')}",
      if (x['trade'] == true) 'Argosy  ·  Trade request',
      if (x['meow'] != null) "Meowcenaries  ·  ${x['meow'].join(', ')}",
      for (final s in seq(x['other']))
        if (!(s == 'Market' && x['buy'] != null ||
            s == 'Argosy' && x['trade'] == true ||
            s == 'Meowcenaries' && x['meow'] != null))
          s,
      if (x['n'].startsWith('Defender Ticket'))
        'Rampage rewards depend on the horde and clear rating.',
      if (x['n'].startsWith('EZ ') || x['n'] == 'First-aid Med')
        'Quest supply box, depending on the quest.',
      if (x['n'].endsWith(' Scroll') && x['c'] == 'Decor')
        'Check Argosy special goods after repeated hunts.',
    ];
    return [
      note("Rarity ${x['ra']}  ·  Carry ${x['max']}  ·  Sell ${x['sell']}"),
      if (x['help'] != null) note(x['help'], color: bodyInk),
      for (final recipe in seq(x['make']))
        ...links('Craft ×${recipe[0]}', recipe[1]),
      if (drops.isNotEmpty) ...[
        heading('Monster drops'),
        chips('rank', ranks),
        note('Chance per roll'),
        for (final d in rows)
          riseTile(d[0], '${d[2]}  ·  ×${d[3]}  ·  ${d[4]}'),
      ],
      ...links('Anomaly investigations', investigations.keys),
      ...links('Related monsters', other),
      if (a.farms.containsKey(path)) ...gathering(),
      if (sources.isNotEmpty) ...[
        heading('Other sources'),
        for (final s in sources) note(s),
      ],
      if (x['scrap'] != null) ...[
        heading('Trade at the Buddy Smithy'),
        for (final d in x['scrap'])
          riseTile(d[0], 'Trade one material  ·  ×${d[1]}'),
      ],
      if (rewards.isNotEmpty)
        fold('Quest rewards  ·  ${rewards.length}', [
          for (final d in rewards)
            riseTile(
              d[0],
              "${a.rise[d[0]]['subtitle']}  ·  ${d[3]} ×${d[1]}  ·  ${d[2]}",
            ),
        ]),
      ...links('Quest objectives', a.related[path] ?? []),
      ...links('Craft with this', a.recipes[path] ?? []),
      for (final e in obj(x['uses']).entries)
        fold(
          "${e.key.replaceAll('equipements', 'equipment')}  ·  ${e.value.length}",
          [for (final s in e.value) note(s)],
        ),
      if (sources.isEmpty &&
          drops.isEmpty &&
          rewards.isEmpty &&
          other.isEmpty &&
          investigations.isEmpty &&
          x['scrap'] == null &&
          x['help'] == null &&
          x['make'] == null &&
          !a.farms.containsKey(path))
        note(
          x['c'] == 'Decor'
              ? 'Room decoration. Check the housekeeper’s customization menu.'
              : 'No specific acquisition method is listed for this entry.',
        ),
    ];
  }

  double rate(List d) =>
      double.tryParse(d[4].toString().replaceAll('%', '')) ?? 0;
  List<Widget> gathering() {
    final sites = a.farms[path]!,
        key = pick('place', sites.keys.first),
        map = a.rise[key],
        ranks = sites[key]!;
    final rank = pick('mapRank', ranks.keys.first), hits = ranks[rank]!;
    return [
      heading('Gathering locations'),
      select('Locale', 'place', {
        for (final k in sites.keys) k: a.rise[k]['n'],
      }, onChange: (_) => filters.remove('mapRank')),
      chips('mapRank', ranks.keys),
      note('${hits.length} possible gathering points  ·  $rank'),
      Semantics(
        label: 'Relative map of gathering points and camps',
        child: AspectRatio(
          aspectRatio: 1.3,
          child: CustomPaint(painter: _MapPlot(map, hits)),
        ),
      ),
      note(
        'Green camps  ·  Orange surface  ·  Purple interior\nNorth is up. Positions are relative. Drops vary.',
      ),
      riseTile(key),
    ];
  }

  List<Widget> location(Json x) {
    final ranks = <String>{for (final point in x['pts']) ...obj(point[3]).keys};
    final rank = pick('rank', ranks.firstOrNull ?? '');
    final items =
        a.farms.keys.where((id) => a.farms[id]![path]?[rank] != null).toList()
          ..sort((u, v) => a.names[u]!.compareTo(a.names[v]!));
    return [
      note(x['route']),
      if (ranks.isNotEmpty) ...[
        heading('Gathering points'),
        chips('rank', ranks),
        note('Choose a material to see its map.'),
        for (final id in items)
          riseTile(
            id,
            "${a.rise[id]['c']}  ·  ${a.farms[id]![path]![rank]!.length} points",
          ),
      ],
      ...links(
        'Quests here',
        a.rise.keys.where((k) => a.rise[k]['p'] == x['n']),
      ),
    ];
  }
}

class _MapPlot extends CustomPainter {
  final Json map;
  final List<List> hits;
  _MapPlot(this.map, this.hits);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = panel;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)),
      paint,
    );
    Offset pos(List p) => Offset(
      8.0 + (p[0] as num) * (size.width - 16) / 100,
      8.0 + (p[1] as num) * (size.height - 16) / 100,
    );
    for (final p in map['pts']) {
      canvas.drawCircle(pos(p), 2, paint..color = const Color(0xff406071));
    }
    for (final p in map['camps']) {
      canvas.drawRect(
        Rect.fromCenter(center: pos(p), width: 11, height: 11),
        paint..color = mint,
      );
    }
    for (final p in hits) {
      canvas.drawCircle(
        pos(p),
        5,
        paint..color = p[2] == 'indoor' ? const Color(0xffd69bf8) : amber,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPlot old) => old.map != map || old.hits != hits;
}
