import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'atlas.dart';

const zeldaTitles = {
  'botw': 'Breath of the Wild',
  'totk': 'Tears of the Kingdom',
};
const packNames = {
  ...zeldaTitles,
  'shiny': 'Pokémon · Shiny previews',
  'field': 'Pokémon · Reference update',
  'gear': 'Rise · Smithy update',
};
const release =
    'https://github.com/maynbyte/GameAtlas/releases/latest/download';
const local = MethodChannel('atlas/local');

class PackStore {
  final Directory root;
  final Json installed = {}, catalog = {};
  final Map<String, String> hashes = {};
  final Map<String, int> sizes = {};
  bool wifiOnly = true;
  bool paused = false;
  PackStore(this.root);

  File file(String name) => File('${root.path}/$name');
  Future<void> start(Atlas a) async {
    await root.create(recursive: true);
    wifiOnly = !await file('mobile').exists();
    for (final key in packNames.keys) {
      final f = file('$key.pack');
      if (!await f.exists()) continue;
      try {
        final raw = await f.readAsBytes();
        apply(a, key, decode(key, raw), raw);
      } on Exception {
        continue;
      }
    }
  }

  void apply(Atlas a, String key, Json data, List<int> bytes) {
    installed[key] = data;
    if (zeldaTitles.containsKey(key)) a.zelda[key] = data;
    hashes[key] = sha256.convert(bytes).toString();
    sizes[key] = bytes.length;
    if (key == 'field') a.field = data;
    if (key == 'gear') a.gear = data;
  }

  Json decode(String key, List<int> bytes) {
    final x = jsonDecode(utf8.decode(bytes));
    if (x is! Json || x['schema'] != 1 || x['key'] != key || x['data'] is! Json)
      throw const FormatException();
    final data = obj(x['data']);
    if (data.isEmpty) throw const FormatException();
    if (key == 'shiny') {
      if (!data.values.every((v) => v is String && v.startsWith('UklG')))
        throw const FormatException();
    } else if (!data.values.every((v) => v is Json)) {
      throw const FormatException();
    }
    return data;
  }

  Future<void> network() async {
    if (wifiOnly && await local.invokeMethod<bool>('wifi') != true)
      throw const SocketException('Wi-Fi required');
  }

  Future<void> refresh() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      await network();
      final response = await (await client.getUrl(
        Uri.parse('$release/atlas-v1.json'),
      )).close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200)
        throw const HttpException('Catalog unavailable');
      final bytes = await response.timeout(const Duration(seconds: 15)).fold(
        <int>[],
        (List<int> b, chunk) {
          if (b.length + chunk.length > 65536) throw const FormatException();
          return b..addAll(chunk);
        },
      );
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Json) throw const FormatException();
      final updates = <String, dynamic>{};
      for (final key in packNames.keys) {
        final x = decoded[key];
        if (x is Json &&
            x['sha'] is String &&
            RegExp(r'^[a-f0-9]{64}$').hasMatch(x['sha']) &&
            x['size'] is int &&
            x['size'] > 0 &&
            x['size'] <= 64 * 1024 * 1024)
          updates[key] = x;
      }
      catalog
        ..clear()
        ..addAll(updates);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> remove(Atlas a, String key) async {
    if (!packNames.containsKey(key)) throw ArgumentError();
    final backup = key == 'field' || key == 'gear'
        ? jsonDecode(await rootBundle.loadString('assets/$key.json'))['data']
        : null;
    for (final suffix in ['partial', 'pack']) {
      final f = file('$key.$suffix');
      if (await f.exists()) await f.delete();
    }
    installed.remove(key);
    if (zeldaTitles.containsKey(key)) {
      a.zelda.remove(key);
      if (a.previews.containsKey(key)) a.zelda[key] = a.previews[key];
    }
    sizes.remove(key);
    hashes.remove(key);
    if (key == 'field') a.field = backup;
    if (key == 'gear') a.gear = backup;
  }

  Future<void> install(
    Atlas a,
    String key,
    void Function(double) progress,
  ) async {
    if (!packNames.containsKey(key)) throw ArgumentError();
    paused = false;
    final String sha = catalog[key]['sha'];
    final int size = catalog[key]['size'];
    final part = file('$key.partial');
    final marker = file('$key.version');
    if (!await marker.exists() || await marker.readAsString() != sha) {
      if (await part.exists()) await part.delete();
      await marker.writeAsString(sha, flush: true);
    }
    int offset = await part.exists() ? await part.length() : 0;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      if (offset < size) {
        await network();
        final request = await client.getUrl(
          Uri.parse('$release/$key-${sha.substring(0, 16)}.pack'),
        );
        if (offset > 0) request.headers.set('Range', 'bytes=$offset-');
        final res = await request.close().timeout(const Duration(seconds: 25));
        if (res.statusCode == 200) {
          offset = 0;
        } else if (res.statusCode != 206 ||
            res.headers.value('content-range')?.startsWith('bytes $offset-') !=
                true) {
          throw const HttpException('Pack unavailable');
        }
        final sink = part.openWrite(
          mode: offset == 0 ? FileMode.write : FileMode.append,
        );
        final check = Stopwatch()..start();
        try {
          await for (final bytes in res.timeout(const Duration(seconds: 20))) {
            if (paused) return;
            if (check.elapsedMilliseconds > 500) {
              await network();
              check.reset();
            }
            offset += bytes.length;
            if (offset > size) throw const FormatException();
            sink.add(bytes);
            progress(offset / size);
          }
        } finally {
          await sink.close();
        }
      }
      if (paused) return;
      final raw = await part.readAsBytes();
      if (raw.length != size || sha256.convert(raw).toString() != sha) {
        await part.delete();
        throw const FormatException();
      }
      final data = decode(key, raw);
      await part.rename(file('$key.pack').path);
      apply(a, key, data, raw);
    } finally {
      client.close(force: true);
    }
  }
}
