import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';
import 'package:game_atlas/main.dart';
import 'package:game_atlas/pokemon_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final atlas = Atlas.parse([
    for (final file in ['rise', 'games', 'dex', 'places'])
      File('assets/$file.json').readAsStringSync(),
  ]);

  test(
    'All Pokédex illustrations ship offline and decode within budget',
    () async {
      final ids = <String>{
        ...atlas.species.keys,
        for (final p in atlas.species.values) ...obj(p['f']).keys,
      };
      expect(ids, containsAll(PokemonArt.missingForms));
      final paths = ids
          .difference(PokemonArt.missingForms)
          .map((id) => 'assets/pokemon/$id.webp')
          .toSet();
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      expect(
        manifest
            .listAssets()
            .where(
              (k) => k.startsWith('assets/pokemon/') && k.endsWith('.webp'),
            )
            .toSet(),
        paths,
      );
      var bytes = 0;
      for (final path in paths) {
        final data = await rootBundle.load(path);
        bytes += data.lengthInBytes;
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        expect(frame.image.width, inInclusiveRange(1, 224), reason: path);
        expect(frame.image.height, inInclusiveRange(1, 224), reason: path);
        frame.image.dispose();
        codec.dispose();
      }
      expect(bytes, lessThan(12 * 1024 * 1024));
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  testWidgets('Caught Pokémon keep their thumbnail and regional art', (
    t,
  ) async {
    final p = Progress()..done.add('species:sw:52');
    await t.pumpWidget(MaterialApp(home: Reader(atlas, p, 'dex:sw')));
    await t.enterText(find.byType(TextField), 'Meowth');
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('assets/pokemon/10161.webp')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('assets/pokemon/10161.webp')));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('assets/pokemon/10161.webp')),
      findsOneWidget,
    );
    await t.tap(find.byType(DropdownButton<String>).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Standard form').last);
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('assets/pokemon/52.webp')),
      findsOneWidget,
    );
    expect(p.done.single, 'species:sw:52');
  });

  testWidgets('Unillustrated ride modes explicitly show the standard artwork', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PokemonArt(
            speciesId: '1007',
            name: 'Koraidon',
            formId: '10264',
            formName: 'Limited Build',
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Standard artwork shown'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('assets/pokemon/1007.webp')),
      findsOneWidget,
    );
  });
}
