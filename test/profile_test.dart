import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';
import 'package:game_atlas/main.dart';

void main() {
  final a = Atlas.parse([
    for (final f in ['rise', 'games', 'dex', 'places', 'field', 'gear'])
      File('assets/$f.json').readAsStringSync(),
  ]);
  test(
    'Profiles keep prior saves and imports never replace existing records',
    () {
      final p = Progress.decode(
        a,
        '{"version":1,"saved":["species:sw:25"],"done":[],"recent":[],"last":"sw"}',
      );
      p.notes['species:sw:25'] = 'Thunder Stone';
      p.favorites.add('species:sw:25');
      p.team.add('25');
      p.done.add('z:totk:Dungeon000');
      final exported = p.exportProfile();
      p.switchPlayer(a, 'Second');
      expect(p.saved, isEmpty);
      expect(p.notes, isEmpty);
      p.done.add('q000102');
      final again = Progress.decode(a, p.encode());
      again.importProfile(a, exported);
      expect(again.player, 'Player 1 (2)');
      expect(again.team, ['25']);
      expect(again.favorites, contains('species:sw:25'));
      expect(again.done, contains('z:totk:Dungeon000'));
      again.switchPlayer(a, 'Second');
      expect(again.done, {'q000102'});
      again.switchPlayer(a, 'Player 1');
      expect(again.notes['species:sw:25'], 'Thunder Stone');
      expect(() => again.importProfile(a, '{}'), throwsFormatException);
      expect(again.player, 'Player 1');
    },
  );
  testWidgets('Switch themes and open progress on a narrow device', (t) async {
    const channel = MethodChannel('atlas/local');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => null);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      lightMode.value = false;
      await t.binding.setSurfaceSize(null);
    });
    await t.binding.setSurfaceSize(const Size(340, 680));
    final p = Progress();
    await t.pumpWidget(AtlasApp(initial: (a, p)));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Profile and settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Light theme'));
    await t.pumpAndSettle();
    expect(p.light, isTrue);
    expect(
      Theme.of(t.element(find.text('Light theme'))).brightness,
      Brightness.light,
    );
    expect(t.takeException(), isNull);
  });
  testWidgets('Open new tools with production datasets', (t) async {
    for (final route in [
      'forge',
      'forge:Head0',
      'plan',
      'team:1',
      'field',
      'field:move33',
      'profile',
    ]) {
      await t.pumpWidget(
        MaterialApp(
          home: Reader(
            a,
            Progress()
              ..team.add('25')
              ..wishlist['GreatSword300'] = 'Upgrade',
            route,
            key: ValueKey(route),
          ),
        ),
      );
      await t.pumpAndSettle();
      if (route == 'plan') {
        expect(find.text('Recipe total · 12000 zenny'), findsOneWidget);
      }
      expect(t.takeException(), isNull, reason: route);
    }
  });
}
