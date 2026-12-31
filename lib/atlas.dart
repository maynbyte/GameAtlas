import 'dart:convert';

typedef Json = Map<String, dynamic>;
Json obj(dynamic v) => v as Json? ?? const {};
List seq(dynamic v) => v as List? ?? const [];
final _strip = RegExp('[^a-z0-9+]');
String norm(String s) => s
    .toLowerCase()
    .replaceAll('é', 'e')
    .replaceAll('♀', 'f')
    .replaceAll('♂', 'm')
    .replaceAll(_strip, '');
String number(String id) => id.padLeft(4, '0');
bool vintage(String g) => g == 'fr' || g == 'lg';

class Atlas {
  final Json zelda = {}, previews = {};
  Json gear = {};
  Json field = {};
  final Json rise, games, dex, places;
  final names = <String, String>{},
      search = <String, String>{},
      bySpecies = <String, String>{},
      locations = <String, String>{};
  final children = <String, List<String>>{};
  final sources = <String, List<List>>{}, rewards = <String, List<List>>{};
  final related = <String, Set<String>>{}, recipes = <String, Set<String>>{};
  // item -> locale -> rank -> coordinates
  final farms = <String, Map<String, Map<String, List<List>>>>{};
  Json get species => dex['p'];
  Json get types => dex['t'];
  List chapters(String g) => games[g]['chapters'];
  List tasks(String g) => seq(games[g]['tasks']);
  List areas(String g, String id) => seq(places[g]?[id]);
  List<String> regions(String g) => {
    if (g != '')
      for (final d in games[g]['decks']) '$d',
    '1',
  }.toList();
  Atlas(this.rise, this.games, this.dex, this.places) {
    for (final id in species.keys) {
      final p = species[id];
      bySpecies[norm(p['n'])] = id;
      (children[p['par'].toString()] ??= []).add(id);
    }
    for (final id in rise.keys) {
      final x = rise[id];
      final terms = [
        x['n'],
        x['c'],
        x['subtitle'],
        x['o'],
        x['win'],
        x['sections'],
        if (x['ramp'] == true) 'rampage',
        if (x['group'] == 'buddies') 'palico palamute',
      ];
      switch (id[0]) {
        case 'p':
          locations[x['n']] = id;
          for (final point in x['pts']) {
            obj(point[3]).forEach((rank, items) {
              for (final item in items) {
                final sites = farms[item] ??= {};
                ((sites[id] ??= {})[rank] ??= []).add(point);
              }
            });
          }
        case 'm':
        case 's':
          obj(x['d']).forEach((rank, rows) {
            for (final row in rows) {
              (sources[row[0]] ??= []).add([id, rank, ...row.skip(1)]);
            }
          });
        case 'q':
        case 'r':
          for (final target in [...x['m'], ...x['i']]) {
            final key = target is List ? target.first : target;
            (related[key] ??= {}).add(id);
            terms.add(rise[key]?['n']);
          }
          for (final row in seq(x['d'])) {
            (rewards[row[0]] ??= []).add([id, ...row.skip(1)]);
          }
        case 'i':
          for (final recipe in seq(x['make'])) {
            for (final item in recipe[1]) {
              (recipes[item] ??= {}).add(id);
            }
          }
      }
      names[id] = norm(x['n']);
      search[id] = norm(terms.whereType<Object>().join(' '));
    }
  }
  static Atlas parse(List<String> files) =>
      Atlas(
          jsonDecode(files[0]),
          jsonDecode(files[1]),
          jsonDecode(files[2]),
          jsonDecode(files[3]),
        )
        ..field = files.length > 4 ? jsonDecode(files[4])['data'] : {}
        ..gear = files.length > 5 ? jsonDecode(files[5])['data'] : {};
  List<String> findRise(String q, Iterable<String> ids) {
    if (q.isEmpty) return ids.toList();
    int score(String k) => names[k] == q
        ? 0
        : names[k]!.startsWith(q)
        ? 1
        : names[k]!.contains(q)
        ? 2
        : 3;
    return ids.where((id) => search[id]!.contains(q)).toList()
      ..sort((a, b) => score(a).compareTo(score(b)));
  }

  String form(String g, String id) => species[id]['natural']?[g] ?? '';
  Json profile(String g, String id, [String? selected]) {
    final p = species[id];
    final Json x = p['f']?[selected ?? form(g, id)] ?? p;
    if (vintage(g) && ['35', '36', '39', '40', '122'].contains(id))
      return {
        ...x,
        't': [id == '122' ? 14 : 1],
      };
    return x;
  }

  num effectiveness(String g, int attack, int defense) =>
      vintage(g) && defense == 9 && (attack == 8 || attack == 17)
      ? 0.5
      : dex['eff'][attack][defense];
  Map<num, List<String>> damage(String g, List defenders) {
    final result = <num, List<String>>{};
    for (int i = 1; i <= (vintage(g) ? 17 : 18); i++) {
      num factor = 1;
      for (final d in defenders.toSet()) {
        factor *= effectiveness(g, i, d);
      }
      if (factor != 1) (result[factor] ??= []).add(types['$i']);
    }
    return result;
  }

  Iterable<String> family(String id) sync* {
    var root = id;
    while (species[root]['par'] != 0) {
      root = species[root]['par'].toString();
    }
    Iterable<String> visit(String key) sync* {
      yield key;
      for (final child in children[key] ?? <String>[]) {
        yield* visit(child);
      }
    }

    yield* visit(root);
  }

  bool valid(String key) {
    if (rise.containsKey(key)) return true;
    if (RegExp(r'^z:(botw|totk):[A-Za-z0-9_-]+$').hasMatch(key)) return true;
    final parts = key.split(':');
    if (parts.length != 3) return false;
    final g = parts[1], id = parts[2];
    if (g != '' && !games.containsKey(g)) return false;
    if (parts[0] == 'species') return species.containsKey(id);
    final index = int.tryParse(id);
    if (index == null || index < 0 || g == '') return false;
    return switch (parts[0]) {
      'chapter' => index < chapters(g).length,
      'task' => index < tasks(g).length,
      _ => false,
    };
  }
}

// Stable edition-qualified keys keep the national list separate from each game.
class Progress {
  String player = 'Player 1';
  bool light = false;
  final profiles = <String, String>{};
  final notes = <String, String>{};
  final favorites = <String>{};

  String exportProfile() => jsonEncode({
    'format': 'GameAtlas-1',
    'name': player,
    'records': records(),
  });

  void importProfile(Atlas a, String raw) {
    final Json backup = jsonDecode(raw);
    if (backup['format'] != 'GameAtlas-1' || backup['records'] is! Json)
      throw const FormatException();
    final candidate = Progress.decode(a, jsonEncode(backup['records']));
    final label = (backup['name'] as String).trim();
    if (label.isEmpty || label.length > 80) throw const FormatException();
    var name = label;
    for (int i = 2; name == player || profiles.containsKey(name); i++) {
      name = '$label ($i)';
    }
    switchPlayer(a, name, initial: candidate);
  }

  void switchPlayer(Atlas a, String next, {Progress? initial}) {
    if (next.isEmpty || next == player) return;
    final target =
        initial ??
        (profiles.containsKey(next)
            ? Progress.decode(a, profiles[next]!)
            : Progress());
    profiles[player] = jsonEncode(records());
    profiles.remove(next);
    player = next;
    saved
      ..clear()
      ..addAll(target.saved);
    done
      ..clear()
      ..addAll(target.done);
    favorites
      ..clear()
      ..addAll(target.favorites);
    recent
      ..clear()
      ..addAll(target.recent);
    team
      ..clear()
      ..addAll(target.team);
    notes
      ..clear()
      ..addAll(target.notes);
    wishlist
      ..clear()
      ..addAll(target.wishlist);
    armor
      ..clear()
      ..addAll(target.armor);
    gathered
      ..clear()
      ..addAll(target.gathered);
    last = target.last;
  }

  final armor = <String, String>{}, wishlist = <String, String>{};
  final gathered = <String, int>{};
  final team = <String>[];
  final saved = <String>{}, done = <String>{};
  final recent = <String>[];
  String last = '';
  bool toggle(Set<String> list, String id) =>
      list.remove(id) ? false : list.add(id);
  void visit(String key) {
    recent.remove(key);
    recent.insert(0, key);
    if (recent.length > 12) recent.removeLast();
  }

  int count(String prefix) => done.where((v) => v.startsWith(prefix)).length;
  String encode() => jsonEncode({
    ...records(),
    'player': player,
    'profiles': profiles,
    'light': light,
  });
  Json records() => {
    'notes': notes,
    'favorites': favorites.toList(),
    'version': 1,
    'team': team,
    'armor': armor,
    'wishlist': wishlist,
    'gathered': gathered,
    'saved': saved.toList(),
    'done': done.toList(),
    'recent': recent,
    'last': last,
  };
  Progress();
  Progress.decode(Atlas a, String raw) {
    final Json data = jsonDecode(raw);
    if (data['version'] != 1)
      throw const FormatException('Unknown save version');
    player = data['player'] ?? 'Player 1';
    light = data['light'] == true;
    profiles.addAll(obj(data['profiles']).cast<String, String>());
    obj(data['notes']).forEach((key, text) {
      if (a.valid(key) && text is String) notes[key] = text;
    });
    favorites.addAll(seq(data['favorites']).whereType<String>().where(a.valid));
    obj(data['armor']).forEach((part, id) {
      if (a.gear[id]?['part'] == part) armor[part] = id;
    });
    obj(data['wishlist']).forEach((id, action) {
      if (['Forge', 'Upgrade'].contains(action) && a.gear[id]?[action] != null)
        wishlist[id] = action;
    });
    obj(data['gathered']).forEach((id, n) {
      if (n is int && n > 0) gathered[id] = n;
    });
    team.addAll(
      seq(
        data['team'],
      ).whereType<String>().where(a.species.containsKey).toSet().take(6),
    );
    saved.addAll((data['saved'] as List).cast<String>().where(a.valid));
    done.addAll((data['done'] as List).cast<String>().where(a.valid));
    recent.addAll(
      (data['recent'] as List).cast<String>().where(a.valid).take(12),
    );
    if (a.games.containsKey(data['last'])) last = data['last'];
  }
  Progress.legacy(Atlas a, String? raw) {
    if (raw == null) return;
    final Json old = jsonDecode(raw);
    if (old['hunter'] != null) {
      final List hunter = jsonDecode(old['hunter']);
      saved.addAll(
        (hunter[0] as List).cast<String>().where(a.rise.containsKey),
      );
      done.addAll((hunter[1] as List).cast<String>().where(a.rise.containsKey));
      recent.addAll(
        (hunter[2] as List).cast<String>().where(a.rise.containsKey),
      );
    }
    if (old['atlas2'] != null) {
      final Json atlas = jsonDecode(old['atlas2']);
      if (a.games.containsKey(atlas['last'])) last = atlas['last'];
      saved.addAll(seq(atlas['pins']).cast<String>().where(a.valid));
      obj(atlas['games']).forEach((g, log) {
        const kinds = {'story': 'chapter', 'side': 'task', 'caught': 'species'};
        kinds.forEach((group, kind) {
          for (final i in seq(log[group])) {
            final key = '$kind:$g:$i';
            if (a.valid(key)) done.add(key);
          }
        });
      });
    }
  }
}
