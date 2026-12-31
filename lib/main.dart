import 'dart:convert';
import 'dart:io';
import 'packs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'atlas.dart';
import 'pokemon_art.dart';

part 'library.dart';
part 'pokemon.dart';
part 'field.dart';
part 'rise.dart';
part 'forge.dart';
part 'manager.dart';
part 'zelda.dart';
part 'profile.dart';

PackStore? packStore;

final _routes = RouteObserver<PageRoute<dynamic>>();
const _channel = MethodChannel('atlas/local');
final lightMode = ValueNotifier(false);
Color get ink =>
    lightMode.value ? const Color(0xfff4f8f7) : const Color(0xff0b1921);
Color get panel => lightMode.value ? Colors.white : const Color(0xff142934);
Color get mint =>
    lightMode.value ? const Color(0xff006451) : const Color(0xff69e2c5);
Color get amber =>
    lightMode.value ? const Color(0xff904400) : const Color(0xffffb678);
Color get muted =>
    lightMode.value ? const Color(0xff415966) : const Color(0xffb2c7ce);
Color get bodyInk => lightMode.value ? const Color(0xff0b1921) : Colors.white;
const tabs = ['library', 'dex', 'saved', 'about'];
const destinations = [
  NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Library'),
  NavigationDestination(icon: Icon(Icons.catching_pokemon), label: 'Pokédex'),
  NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
  NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
];

Future<Progress> loadProgress(Atlas atlas) async {
  final value = await _channel.invokeMethod<String>('load');
  if (value != null) return Progress.decode(atlas, value);
  final imported = Progress.legacy(
    atlas,
    await _channel.invokeMethod<String>('legacy'),
  );
  await _channel.invokeMethod<void>('store', imported.encode());
  return imported;
}

Future<(Atlas, Progress)> loadLibrary() async {
  final files = await Future.wait([
    for (final key in ['rise', 'games', 'dex', 'places', 'field', 'gear'])
      rootBundle.loadString('assets/$key.json'),
  ]);
  final atlas = await compute(Atlas.parse, files);
  atlas.previews.addAll(
    jsonDecode(await rootBundle.loadString('assets/preview.json')),
  );
  atlas.zelda.addAll(atlas.previews);
  final dir = await _channel.invokeMethod<String>('directory');
  if (dir != null) {
    packStore = PackStore(Directory('$dir/packs'));
    await packStore!.start(atlas);
  }
  final p = await loadProgress(atlas);
  lightMode.value = p.light;
  return (atlas, p);
}

void main() => runApp(const AtlasApp());

class AtlasApp extends StatefulWidget {
  const AtlasApp({super.key, this.initial});
  final (Atlas, Progress)? initial;
  @override
  State<AtlasApp> createState() => _AtlasAppState();
}

class _AtlasAppState extends State<AtlasApp> {
  late Future<(Atlas, Progress)> loading = widget.initial == null
      ? loadLibrary()
      : Future.value(widget.initial);
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: lightMode,
    builder: (_, light, __) => MaterialApp(
      title: 'Game Atlas',
      navigatorObservers: [_routes],
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: light ? Brightness.light : Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: mint,
          brightness: light ? Brightness.light : Brightness.dark,
          surface: panel,
          primary: mint,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: ink,
          foregroundColor: bodyInk,
          centerTitle: false,
          scrolledUnderElevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: FutureBuilder(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Unable to open your guides or progress. Check storage and Android System WebView, then try again. Your previous records have been left in place.',
                      ),
                      FilledButton(
                        onPressed: () =>
                            setState(() => loading = loadLibrary()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          if (!snapshot.hasData)
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          final (a, p) = snapshot.data!;
          return Reader(a, p, 'library');
        },
      ),
    ),
  );
}

class Reader extends StatefulWidget {
  const Reader(this.atlas, this.progress, this.path, {super.key});
  final Atlas atlas;
  final Progress progress;
  final String path;
  @override
  State<Reader> createState() => _ReaderState();
}

class _ReaderState extends State<Reader> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) _routes.subscribe(this, route);
  }

  // Re-read progress even when several chapters replaced the original route.
  @override
  void didPopNext() => setState(() {});
  Atlas get a => widget.atlas;
  Progress get p => widget.progress;
  String get path => widget.path;
  late final parts = path.split(':');
  late final page = parts.first;
  late String game = parts.length > 1 ? parts[1] : '';
  String? busy, feedback;
  double transfer = 0;
  final input = TextEditingController();
  final filters = <String, String>{};
  String get query => norm(input.text);
  String pick(String key, [String fallback = '']) => filters[key] ?? fallback;
  void change(VoidCallback action) => setState(action);
  @override
  void dispose() {
    if (busy != null) packStore?.paused = true;
    _routes.unsubscribe(this);
    input.dispose();
    super.dispose();
  }

  Future<void> save() async {
    try {
      await _channel.invokeMethod<void>('store', p.encode());
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Progress could not be saved.'),
            action: SnackBarAction(label: 'Retry', onPressed: save),
          ),
        );
    }
  }

  void go(String next, {bool replace = false}) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (next == path) return;
    final nav = Navigator.of(context);
    if (next == 'library') {
      nav.popUntil((r) => r.isFirst);
      return;
    }
    if (a.valid(next)) {
      p.visit(next);
      save();
    }
    if (['game', 'chapter', 'task'].contains(next.split(':').first)) {
      p.last = next.split(':')[1];
      save();
    }
    final route = MaterialPageRoute<void>(builder: (_) => Reader(a, p, next));
    if (replace) {
      nav.pushReplacement(route);
    } else {
      nav.push(route);
    }
  }

  void mark(Set<String> list) {
    setState(() {
      p.toggle(list, path);
    });
    save();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final detail = a.valid(path);
    final (title, children) = switch (page) {
      'profile' => ('My progress', profileView()),
      'library' => ('Game Atlas', library()),
      'catalog' => ('Pokémon', catalog()),
      'game' => ('Pokémon', adventure()),
      'chapter' || 'task' => (a.games[game]['n'] as String, objective()),
      'tasks' => ('Optional objectives', tasks()),
      'dex' => ('Pokédex', pokedex()),
      'species' => (
        game == '' ? 'National Pokédex' : a.games[game]['n'] as String,
        species(),
      ),
      'field' => ('Pokémon tools', fieldGuide()),
      'team' => ('Team builder', teamBuilder()),
      'types' => ('Type matchups', matchups()),
      'saved' => ('Saved', saved()),
      'about' => ('About', about()),
      'zelda' => (zeldaTitles[game]!, hyrule()),
      'z' => (zeldaTitles[game]!, zeldaEntry()),
      'map' => ('Hyrule map', hyruleMap()),
      'packs' => ('Wiki manager', manager()),
      'forge' => ('Smithy', smithy()),
      'plan' => ('Hunting plan', huntingPlan()),
      'rise' => ('Monster Hunter Rise', hunter()),
      'board' => (boardTitle(game), board()),
      _ => ('Field guide', riseDetail()),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          if (path == 'library')
            IconButton(
              tooltip: 'Profile and settings',
              onPressed: () => go('profile'),
              icon: const Icon(Icons.account_circle_outlined),
            ),
          if (detail)
            IconButton(
              tooltip: 'Personal notes and favorites',
              onPressed: editEntry,
              icon: Icon(
                p.favorites.contains(path)
                    ? Icons.star
                    : p.notes.containsKey(path)
                    ? Icons.sticky_note_2
                    : Icons.more_vert,
              ),
            ),
          if (detail)
            IconButton(
              tooltip: p.saved.contains(path) ? 'Remove bookmark' : 'Bookmark',
              onPressed: () => mark(p.saved),
              icon: Icon(
                p.saved.contains(path) ? Icons.bookmark : Icons.bookmark_border,
                color: amber,
              ),
            ),
          if (path != 'library')
            IconButton(
              tooltip: 'Game library',
              onPressed: () => go('library'),
              icon: const Icon(Icons.home_outlined),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text('●  Offline', style: TextStyle(color: mint)),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView.builder(
              key: PageStorageKey(path),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              itemCount: children.length,
              itemBuilder: (_, i) => children[i],
            ),
          ),
        ),
      ),
      bottomNavigationBar: tabs.contains(path)
          ? NavigationBar(
              selectedIndex: tabs.indexOf(path),
              destinations: destinations,
              onDestinationSelected: (i) =>
                  go(tabs[i], replace: path != 'library'),
            )
          : null,
    );
  }

  Widget tile(
    String title,
    String sub,
    String next, {
    Widget? leading,
    IconData icon = Icons.menu_book_outlined,
    Color? color,
  }) {
    final complete = p.done.contains(next);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: panel,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 3,
          ),
          leading:
              leading ??
              Icon(
                complete ? Icons.check_circle : icon,
                color: complete ? mint : color ?? mint,
              ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: sub.isEmpty
              ? null
              : Text(sub, style: TextStyle(color: muted, fontSize: 13)),
          trailing: Icon(
            p.saved.contains(next) ? Icons.bookmark : Icons.chevron_right,
            size: 20,
            color: p.saved.contains(next) ? amber : muted,
          ),
          onTap: () => go(next),
        ),
      ),
    );
  }

  Widget search(String hint) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: TextField(
      controller: input,
      onChanged: (_) => change(() {}),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: input.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear',
                onPressed: () => change(input.clear),
                icon: const Icon(Icons.close),
              ),
      ),
    ),
  );
  Widget chips(String key, Iterable<String> options) {
    final value = pick(key, options.first);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in options)
            Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ChoiceChip(
                label: Text(s),
                selected: s == value,
                onSelected: (_) => change(() => filters[key] = s),
              ),
            ),
        ],
      ),
    );
  }

  Widget select(
    String label,
    String key,
    Map<String, String> options, {
    void Function(String)? onChange,
    String? first,
  }) {
    final value = pick(key, first ?? options.keys.first);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 4,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            items: [
              for (final e in options.entries)
                DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) {
              if (v != null)
                change(() {
                  filters[key] = v;
                  onChange?.call(v);
                });
            },
          ),
        ),
      ),
    );
  }

  Widget toggle(String action, String completed) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: FilledButton.icon(
      onPressed: () => mark(p.done),
      icon: Icon(p.done.contains(path) ? Icons.undo : Icons.check),
      label: Text(p.done.contains(path) ? '$completed · undo' : action),
    ),
  );
  Widget nextButton(String label, String next) => FilledButton.tonal(
    onPressed: () => go(next, replace: true),
    child: Text(label),
  );
}

Widget heading(String s) => Padding(
  padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
  child: Text(
    s,
    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
  ),
);
Widget titleText(String s) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 6),
  child: Text(
    s,
    style: const TextStyle(
      fontSize: 29,
      height: 1.12,
      fontWeight: FontWeight.w800,
    ),
  ),
);
Widget note(String s, {Color? color}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
  child: Text(
    s,
    style: TextStyle(color: color ?? muted, height: 1.48, fontSize: 15),
  ),
);
Widget meter(int n, int total, String label) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    note('$n / $total $label', color: mint),
    LinearProgressIndicator(
      value: total == 0 ? 0 : n / total,
      borderRadius: BorderRadius.circular(6),
      minHeight: 7,
    ),
    const SizedBox(height: 14),
  ],
);
Widget fold(String label, List<Widget> children) => ExpansionTile(
  key: PageStorageKey(label),
  title: Text(label),
  tilePadding: const EdgeInsets.symmetric(horizontal: 4),
  children: children,
);
Widget empty() =>
    note('No matches. Try a shorter search or change the filters.');
List<Widget> steps(List items) => [
  for (final (i, s) in items.indexed)
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 10, 0),
          child: CircleAvatar(
            radius: 13,
            backgroundColor: panel,
            child: Text(
              '${i + 1}',
              style: TextStyle(color: mint, fontSize: 12),
            ),
          ),
        ),
        Expanded(child: note(s, color: bodyInk)),
      ],
    ),
];
