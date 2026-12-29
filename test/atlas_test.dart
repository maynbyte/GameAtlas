import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';
import 'package:game_atlas/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = Atlas.parse([
    for (final file in ['rise', 'games', 'dex', 'places'])
      File('assets/$file.json').readAsStringSync(),
  ]);
  const channel = MethodChannel('atlas/local');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(
    () => messenger.setMockMethodCallHandler(channel, (call) async => null),
  );
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Walkthroughs, battle teams, encounter tables and regional IDs', () {
    expect(a.games.length, 28);
    expect(a.species.length, 1025);
    expect(
      a.games.values
          .where((x) => x['part'] == 'Adventure')
          .expand((x) => seq(x['chapters']))
          .length,
      246,
    );
    expect(a.tasks('la').length, 122);
    expect(a.tasks('za').length, 203);
    expect(a.chapters('sc')[0]['s'], contains('Koraidon'));
    expect(a.chapters('vi')[0]['s'], contains('Miraidon'));
    expect(a.chapters('sc')[1]['teams'].toString(), contains('Teddiursa'));
    for (final g in a.games.keys) {
      for (final chapter in a.chapters(g)) {
        expect(chapter.toString(), isNot(contains('|')));
        expect(chapter['n'], isNotEmpty);
      }
      for (final region in a.regions(g)) {
        expect(a.dex['dexNames'][region], isNotNull);
        for (final id in a.dex['d'][region]) {
          expect(a.profile(g, '$id')['s'], hasLength(6));
        }
      }
    }
    for (final id in a.species.keys) {
      expect(a.family(id), contains(id));
      for (final form in [a.species[id], ...obj(a.species[id]['f']).values]) {
        expect(form['s'], hasLength(6));
        for (final rows in obj(form['l']).values) {
          for (final m in rows) {
            if (a.dex['m']['${m[1]}'] == null) fail('Unknown move $m');
          }
        }
      }
    }
  });
  test('Modern and Kanto rules and regional forms', () {
    expect(a.damage('', [10, 3])[4], contains('Rock'));
    expect(a.damage('fr', [9])[0.5], contains('Ghost'));
    expect(a.profile('fr', '35')['t'], [1]);
    expect(a.profile('sw', '52')['n'], 'Galar');
    expect(a.damage('', [10, 10]), a.damage('', [10]));
  });
  test('All Rise entries retain routes and references', () {
    expect(a.rise.length, 2705);
    expect(a.rise.keys.where((k) => k.startsWith('q')).length, 701);
    for (final entry in a.rise.entries) {
      final x = entry.value;
      expect(x['n'], isNotEmpty);
      if (x['group'] == 'quests') {
        expect(x['steps'], isNotEmpty);
        if (x['p'] != null) expect(a.locations[x['p']], isNotNull);
      }
      for (final k in [...seq(x['links']), ...seq(x['related'])]) {
        expect(a.rise.containsKey(k), isTrue, reason: k);
      }
    }
    expect(a.farms['i0730']?['p01']?['LR'], isNotEmpty);
    expect(a.recipes['i0125'], contains('i0007'));
    expect(a.rise['r108']['win'], 'Lottery Box');
    final ruby = a.findRise('rathianruby', a.rise.keys).first;
    expect(a.sources[ruby]!.any((e) => e[1] == 'MR'), isTrue);
  });
  test('Import once, then use SQLite snapshot even after undo', () async {
    String? data;
    var reads = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'load') return data;
      if (call.method == 'store') {
        data = call.arguments;
        return null;
      }
      reads++;
      return jsonEncode({
        'hunter': jsonEncode([
          ['i0730'],
          ['q000102'],
          ['i0007'],
        ]),
        'atlas2': jsonEncode({
          'pins': [
            'species:sw:25',
            'chapter:sw:0',
            'task:la:0',
            'chapter:xx:9',
          ],
          'last': 'sw',
          'games': {
            'sw': {
              'caught': [25],
              'story': [0],
            },
            'la': {
              'side': [0],
            },
            '': {
              'caught': [1],
            },
          },
        }),
      });
    });
    final p = await loadProgress(a);
    expect(
      p.saved,
      unorderedEquals(['i0730', 'species:sw:25', 'chapter:sw:0', 'task:la:0']),
    );
    expect(
      p.done,
      unorderedEquals([
        'species:sw:25',
        'species::1',
        'chapter:sw:0',
        'task:la:0',
        'q000102',
      ]),
    );
    expect(p.recent, ['i0007']);
    expect(p.last, 'sw');
    p.toggle(p.done, 'species:sw:25');
    await channel.invokeMethod<void>('store', p.encode());
    expect((await loadProgress(a)).done, isNot(contains('species:sw:25')));
    expect(reads, 1);
  });
  test('Malformed old data does not create an empty replacement', () async {
    var writes = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'store') writes++;
      return call.method == 'legacy' ? jsonEncode({'hunter': '['}) : null;
    });
    await expectLater(loadProgress(a), throwsFormatException);
    expect(writes, 0);
  });
  testWidgets('Search, back, bookmark and catch in one edition', (t) async {
    final p = Progress();
    await t.pumpWidget(AtlasApp(initial: (a, p)));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Katy');
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Cortondo').first);
    await t.pumpAndSettle();
    expect(find.text('Teddiursa'), findsOneWidget);
    await t.tap(find.byTooltip('Bookmark'));
    await t.pumpAndSettle();
    await t.tap(find.text('Teddiursa'));
    await t.pumpAndSettle();
    await t.tap(find.text('Mark as caught'));
    await t.pumpAndSettle();
    expect(p.saved.single, 'chapter:sc:1');
    expect(p.done.single, 'species:sc:216');
    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Katy'), findsOneWidget);
  });
  testWidgets('Narrow screens build without layout or type errors', (t) async {
    await t.binding.setSurfaceSize(const Size(320, 720));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final p = Progress()
      ..saved.addAll(['task:la:0', 'chapter:sc:1', 'species::25', 'i0007']);
    for (final path in [
      'library',
      'saved',
      'catalog',
      'game:la',
      'tasks:za',
      'chapter:sc:1',
      'task:la:0',
      'dex:sc',
      'types:fr',
      'species:sw:25',
      'species::1',
      'rise',
      'board:quests',
      'board:items',
      'q000102',
      'q010706',
      'r108',
      'p01',
      'gcat',
      'i0007',
      'i0730',
      'm001_00',
      a.findRise('rathianruby', a.rise.keys).first,
    ]) {
      await t.pumpWidget(
        MaterialApp(home: Reader(a, p, path, key: ValueKey(path))),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: path);
    }
  });
  testWidgets('Quest completion, item navigation, plot and undo survive back', (
    t,
  ) async {
    final p = Progress();
    await t.pumpWidget(MaterialApp(home: Reader(a, p, 'board:quests')));
    await t.enterText(find.byType(TextField), 'Roly-poly');
    await t.pumpAndSettle();
    await t.tap(find.text('Roly-poly Lanterns'));
    await t.pumpAndSettle();
    await t.tap(find.text('Mark as cleared'));
    await t.pumpAndSettle();
    expect(p.done, contains('q000102'));
    await t.scrollUntilVisible(
      find.text('Firelantern'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Firelantern'));
    await t.pumpAndSettle();
    expect(find.textContaining('possible gathering points'), findsOneWidget);
    await t.tap(find.byTooltip('Bookmark'));
    await t.pumpAndSettle();
    expect(p.saved, contains('i0730'));
    await t.pageBack();
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Cleared · undo'),
      -170,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Cleared · undo'));
    await t.pumpAndSettle();
    expect(p.done, isEmpty);
  });
  testWidgets('Changing the Pokédex edition keeps catches independent', (
    t,
  ) async {
    final p = Progress()..done.add('species:sw:25');
    await t.pumpWidget(MaterialApp(home: Reader(a, p, 'dex:sw')));
    await t.tap(find.text('Caught'));
    await t.pumpAndSettle();
    expect(find.text('Pikachu'), findsOneWidget);
    await t.tap(find.byType(DropdownButton<String>).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Shield').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Caught'));
    await t.pumpAndSettle();
    expect(find.text('Pikachu'), findsNothing);
    expect(find.textContaining('0 / '), findsOneWidget);
  });
}
