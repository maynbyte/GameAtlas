import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';
import 'package:game_atlas/main.dart';
import 'package:game_atlas/packs.dart';

void main() {
  final a = Atlas({}, {}, {'p': <String, dynamic>{}}, {});
  for (final g in zeldaTitles.keys) {
    final pack = Directory(
      'packs',
    ).listSync().whereType<File>().singleWhere((f) => f.path.contains('/$g-'));
    final Json rows = jsonDecode(pack.readAsStringSync())['data'];
    a.zelda[g] = rows;
    test('$g map and collection records have stable save keys', () {
      expect(
        rows.values.where((x) => x['group'] == 'Shrines'),
        hasLength(g == 'botw' ? 136 : 152),
      );
      expect(rows.values.where((x) => x['group'] == 'Koroks'), hasLength(900));
      if (g == 'totk') {
        expect(
          rows.values.where((x) => x['group'] == 'Lightroots'),
          hasLength(120),
        );
        expect(
          rows.values.where((x) => x['group'] == 'Devices'),
          hasLength(30),
        );
        expect(
          rows['Dungeon000']['text'],
          contains(rows['CheckPoint000']['n']),
        );
      }
      for (final id in rows.keys) {
        expect(a.valid('z:$g:$id'), isTrue, reason: id);
      }
      final p = Progress()..done.add('z:$g:Dungeon000');
      expect(Progress.decode(a, p.encode()).done, p.done);
    });
    testWidgets('$g opens map and details', (t) async {
      for (final route in [
        'zelda:$g',
        'map:$g:Dungeon000',
        'z:$g:Dungeon000',
        'z:$g:entry1',
      ]) {
        await t.pumpWidget(
          MaterialApp(home: Reader(a, Progress(), route, key: ValueKey(route))),
        );
        await t.pumpAndSettle();
        if (route.endsWith('entry1')) {
          expect(find.text('View image online'), findsOneWidget);
          expect(find.byType(Image), findsNothing);
        }
        expect(t.takeException(), isNull);
      }
    });
  }
}
