part of 'main.dart';

extension FieldGuide on _ReaderState {
  List<Widget> fieldGuide() {
    const groups = ['Moves', 'Abilities', 'Items', 'Natures'];
    final group = pick('group', groups.first);
    final entry = a.field[game];
    String info(Json x) => [
      if (x['type'] != null) a.types[x['type']],
      x['text'],
      x['detail'],
    ].whereType<String>().where((s) => s.isNotEmpty).join('\n');
    if (entry != null)
      return [
        titleText(entry['n']),
        note(info(entry)),
        nextButton('Browse the reference', 'field'),
      ];
    final results = a.field.values
        .where((x) => x['group'] == group && norm(x['n']).contains(query))
        .toList();
    return [
      note('National reference · Availability and effects vary by game.'),
      chips('group', groups),
      search('Find by name'),
      if (results.isEmpty) empty(),
      for (final x in results)
        Builder(builder: (_) => fold(x['n'], [note(info(x))])),
    ];
  }

  List<Widget> breeding(String id) {
    final egg = a.field['egg$id'];
    if (egg == null) return [];
    return [
      fold('Breeding and shiny comparison', [
        note(
          'Egg groups · ${egg["groups"].join(" / ")}\nHatch cycles · ${egg["cycles"]}',
        ),
        note(
          'In games with breeding, most pairs need opposite sexes and a shared egg group. Ditto pairs with most breedable species, including genderless ones, but never another Ditto. No-eggs species cannot breed.',
        ),
        note('Standard species artwork · Normal and shiny'),
        if (packStore?.installed['shiny']?[id] case final String bytes)
          Row(
            children: [
              Expanded(
                child: Image.asset(
                  'assets/pokemon/$id.webp',
                  height: 125,
                  semanticLabel: 'Normal',
                ),
              ),
              Expanded(
                child: Image.memory(
                  base64Decode(bytes),
                  height: 125,
                  semanticLabel: 'Shiny',
                  errorBuilder: (_, e, s) => note('Art unavailable'),
                ),
              ),
            ],
          )
        else
          nextButton('Get the shiny preview pack', 'packs'),
        note('Artwork does not imply that the shiny can be obtained.'),
      ]),
      nextButton('Compare or build a team', 'team:$id'),
    ];
  }

  List<Widget> teamBuilder() {
    final team = p.team;
    final matches = a.species.keys
        .where(
          (id) =>
              !team.contains(id) &&
              (query.isEmpty
                  ? game == id
                  : norm(a.species[id]['n']).contains(query) || id == query),
        )
        .take(15);
    final weak = <String, int>{};
    for (final id in team) {
      for (final e in a.damage('', a.species[id]['t']).entries) {
        if (e.key > 1)
          for (final type in e.value) {
            weak[type] = (weak[type] ?? 0) + 1;
          }
      }
    }
    Widget member(String id, bool selected) => ListTile(
      leading: thumbnail('', id),
      title: Text(a.species[id]['n']),
      subtitle: Text(typesText(a.species[id]['t'])),
      trailing: Icon(
        selected ? Icons.remove_circle_outline : Icons.add_circle_outline,
      ),
      onTap: () {
        change(() {
          if (selected) {
            team.remove(id);
          } else if (team.length < 6) {
            team.add(id);
            input.clear();
          }
        });
        save();
      },
    );
    return [
      titleText('Your team · ${team.length}/6'),
      note('Standard forms · Modern stats before abilities and items'),
      for (final id in team) member(id, true),
      if (team.length < 6) ...[
        search('Add by name or national number'),
        for (final id in matches) member(id, false),
      ],
      if (team.isNotEmpty) ...[
        heading('Weak to incoming attacks'),
        note(weak.entries.map((e) => '${e.key} × ${e.value}').join('   ·   ')),
        heading('Compare base stats'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 18,
            columns: [
              const DataColumn(label: Text('Stat')),
              for (final id in team)
                DataColumn(label: Text(a.species[id]['n'])),
            ],
            rows: [
              for (final (i, label) in [
                'HP',
                'Attack',
                'Defense',
                'Sp. Atk',
                'Sp. Def',
                'Speed',
              ].indexed)
                DataRow(
                  cells: [
                    DataCell(Text(label)),
                    for (final id in team)
                      DataCell(Text('${a.species[id]["s"][i]}')),
                  ],
                ),
            ],
          ),
        ),
      ],
    ];
  }
}
