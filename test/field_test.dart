import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';
import 'dart:io';

void main() {
  test('National references and persisted team membership', () {
    final a = Atlas.parse([
      for (final f in ['rise', 'games', 'dex', 'places', 'field'])
        File('assets/$f.json').readAsStringSync(),
    ]);
    expect(a.field['move33']['n'], 'Tackle');
    expect(a.field['egg1']['groups'], contains('monster'));
    final p = Progress()..team.addAll(['1', '1', '25', 'bad']);
    expect(Progress.decode(a, p.encode()).team, ['1', '25']);
  });
}
