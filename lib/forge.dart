part of 'main.dart';

extension Smithy on _ReaderState {
  Widget gearTile(String id, [String? subtitle]) {
    final x = a.gear[id];
    if (x == null) return note(id);
    return tile(
      x['n'],
      subtitle ?? '${x["group"]} · ${x["text"].split("\n").first}',
      'forge:$id',
      icon: Icons.hardware,
    );
  }

  Widget planAction(String title, VoidCallback action) => FilledButton.tonal(
    onPressed: () {
      change(action);
      save();
    },
    child: Text(title),
  );

  List<Widget> smithy() {
    final x = a.gear[game];
    if (x == null) {
      final groups =
          a.gear.values.map<String>((e) => e['group']).toSet().toList()..sort();
      final selected = pick('category');
      final matches = a.gear.keys.where((k) {
        final r = a.gear[k];
        return (selected == '' || r['group'] == selected) &&
            norm(
              '${r["n"]} ${r["part"] ?? ""} ${obj(r["skills"]).keys.map((i) => a.gear[i]?["n"]).join(" ")}',
            ).contains(query);
      }).toList();
      return [
        tile(
          'Armor set and wishlist',
          '${p.armor.length}/5 pieces · ${p.wishlist.length} recipes',
          'plan',
        ),
        select('Equipment', 'category', choices('All categories', groups)),
        search('Name, armor slot or skill'),
        note('${matches.length} results · Rise and Sunbreak'),
        for (final id in matches) Builder(builder: (_) => gearTile(id)),
      ];
    }
    final part = x['part'];
    final equipped = p.armor[part] == game;
    return [
      note(x['group'], color: amber),
      titleText(x['n']),
      note(x['text']),
      if (seq(x['slots']).isNotEmpty)
        note('Slot levels · ${x["slots"].join(" / ")}'),
      if (part != null) ...[
        note(
          'Fire / Water / Thunder / Ice / Dragon\n${x["stats"].skip(1).join(" / ")}',
        ),
        planAction(equipped ? 'Unequip' : 'Equip $part', () {
          if (equipped) {
            p.armor.remove(part);
          } else {
            p.armor[part] = game;
          }
        }),
      ],
      for (final e in obj(x['skills']).entries)
        gearTile(e.key, 'Level ${e.value}'),
      if (x['previous'] != null) ...[
        heading('Upgrade from'),
        gearTile(x['previous']),
      ],
      if (seq(x['next']).isNotEmpty) ...[
        heading('Upgrade into'),
        for (final id in x['next']) gearTile(id),
      ],
      for (final action in ['Forge', 'Upgrade'])
        if (x[action] != null) ...[
          heading(action),
          if (x['prices']?[action] case final int price)
            note('$price zenny', color: amber),
          for (final e in obj(x[action]).entries)
            if (a.rise.containsKey(e.key))
              riseTile(e.key, '× ${e.value} · Find sources')
            else
              note('${e.key} × ${e.value}'),
          planAction(
            p.wishlist[game] == action
                ? 'Remove from wishlist'
                : 'Plan this recipe',
            () {
              if (p.wishlist[game] == action) {
                p.wishlist.remove(game);
              } else {
                p.wishlist[game] = action;
              }
            },
          ),
        ],
      nextButton('View hunting plan', 'plan'),
    ];
  }

  List<Widget> huntingPlan() {
    final stats = List.filled(6, 0),
        skills = <String, int>{},
        materials = <String, int>{};
    void total(Map<String, int> target, Json inputs) {
      inputs.forEach((k, v) => target[k] = (target[k] ?? 0) + (v as int));
    }

    for (final id in p.armor.values) {
      final x = a.gear[id];
      for (int i = 0; i < 6; i++) {
        stats[i] += x['stats'][i] as int;
      }
      total(skills, obj(x['skills']));
    }
    var cost = 0;
    var missing = 0;
    p.wishlist.forEach((id, action) {
      final gear = a.gear[id];
      total(materials, obj(gear?[action]));
      if (gear?['prices']?[action] case final int price) {
        cost += price;
      } else {
        missing++;
      }
    });
    return [
      titleText('Armor · ${p.armor.length}/5'),
      note(
        'Base defense ${stats.first}\nFire / Water / Thunder / Ice / Dragon\n${stats.skip(1).join(" / ")}',
      ),
      note('Raw skill points before caps, upgrades and set effects.'),
      for (final id in p.armor.values) gearTile(id),
      for (final e in skills.entries) gearTile(e.key, '${e.value} pts'),
      heading('Wishlist'),
      if (p.wishlist.isNotEmpty)
        note('Recipe total · $cost zenny', color: amber),
      if (missing > 0)
        note('$missing unpriced recipes excluded. Check for a smithy update.'),
      if (p.wishlist.isEmpty)
        note('Open an equipment entry and choose a recipe to plan.'),
      for (final e in p.wishlist.entries) gearTile(e.key, e.value),
      nextButton('Browse the smithy', 'forge'),
      if (materials.isNotEmpty)
        heading('Materials · Tap an item for farming routes'),
      for (final e in materials.entries) ...[
        if (a.rise.containsKey(e.key)) riseTile(e.key) else note(e.key),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Use one',
              onPressed: (p.gathered[e.key] ?? 0) == 0
                  ? null
                  : () {
                      change(() => p.gathered[e.key] = p.gathered[e.key]! - 1);
                      save();
                    },
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('${p.gathered[e.key] ?? 0} / ${e.value}'),
            IconButton(
              tooltip: 'Collect one',
              onPressed: () {
                change(() => p.gathered[e.key] = (p.gathered[e.key] ?? 0) + 1);
                save();
              },
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    ];
  }
}
