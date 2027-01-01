import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';

void main() {
  test('Equipment, material links and active plans survive upgrades', () {
    final a = Atlas.parse([
      for (final f in ['rise', 'games', 'dex', 'places', 'field', 'gear'])
        File('assets/$f.json').readAsStringSync(),
    ]);
    expect(a.gear['GreatSword0']['Upgrade']['Ore points'], 8);
    expect(a.gear['GreatSword300']['prices']['Forge'], 18000);
    expect(a.gear['GreatSword300']['prices']['Upgrade'], 12000);
    expect(a.gear['Head0']['Forge']['i0131'], 1);
    expect(a.rise['i0131']['n'], 'Iron Ore');
    expect(a.gear['MrDeco1']['n'], 'Hard Fire Res Jewel 4');
    expect(a.gear['MrDeco133']['n'], 'Bloodening Jewel 3');
    expect(a.gear['MrDeco133']['skills']['Skill200'], 1);
    expect(a.gear['Skill200']['n'], 'Blood Rite');
    expect(a.gear.containsKey('MrDeco0'), isFalse);
    for (final x in a.gear.values) {
      for (final action in ['Forge', 'Upgrade']) {
        if (x[action] != null) expect(x['prices'][action], isA<int>());
      }
      for (final skill in obj(x['skills']).keys) {
        expect(a.gear[skill]?['group'], 'Skills', reason: skill);
      }
      for (final id in seq(x['next'])) {
        expect(a.gear.containsKey(id), isTrue);
      }
    }
    final p = Progress()
      ..armor['Head'] = 'Head0'
      ..wishlist['GreatSword0'] = 'Upgrade'
      ..gathered['i0131'] = 2;
    final r = Progress.decode(a, p.encode());
    expect(r.armor, p.armor);
    expect(r.gathered, p.gathered);
    expect(r.wishlist, p.wishlist);
  });
}
