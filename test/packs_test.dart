import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_atlas/atlas.dart';
import 'package:game_atlas/packs.dart';

void main() {
  test(
    'A completed partial is verified, installed offline, reopened and removed',
    () async {
      final temp = await Directory.systemTemp.createTemp();
      addTearDown(() => temp.delete(recursive: true));
      final store = PackStore(temp);
      final a = Atlas({}, {}, {'p': <String,dynamic>{}}, {});
      store.catalog.addAll(
        jsonDecode(File('packs/atlas-v1.json').readAsStringSync()),
      );
      const key = 'shiny';
      final String sha = store.catalog[key]['sha'];
      await store.file('shiny.version').writeAsString(sha);
      final valid = File('packs/shiny-${sha.substring(0, 16)}.pack');
      await valid.copy(store.file('shiny.partial').path);
      await store.install(a, key, (_) {});
      final reopened = PackStore(temp);
      await reopened.start(a);
      expect(reopened.installed[key]['1'], startsWith('UklG'));
      final corrupted = await valid.readAsBytes();
      corrupted[0] = 0;
      await store.file('shiny.partial').writeAsBytes(corrupted);
      await expectLater(store.install(a, key, (_) {}), throwsFormatException);
      expect(store.file('shiny.pack').existsSync(), isTrue);
      await reopened.remove(a, key);
      expect(store.file('shiny.pack').existsSync(), isFalse);
    },
  );
}
