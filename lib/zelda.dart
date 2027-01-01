part of 'main.dart';

extension Zelda on _ReaderState {
  Widget zeldaTile(String g) => tile(
    zeldaTitles[g]!,
    a.zelda[g] == null
        ? 'Get offline pack'
        : '${p.count("z:$g:")} marked · Guide, map and compendium',
    'zelda:$g',
    icon: Icons.terrain_outlined,
    color: amber,
  );
  Widget zTile(String g, String id) {
    final x = a.zelda[g]?[id];
    if (x == null)
      return tile(zeldaTitles[g]!, 'Get the pack to view $id', 'packs');
    return tile(
      x['n'],
      '${x["group"]} · ${zeldaTitles[g]}',
      'z:$g:$id',
      icon: Icons.explore_outlined,
    );
  }

  List<Widget> hyrule() {
    final guide = obj(a.zelda[game]);
    if (guide.isEmpty)
      return [
        titleText(zeldaTitles[game]!),
        note(
          'Install this guide once to use it offline. Bookmarks and checklist progress survive removal.',
        ),
        nextButton('Open wiki manager', 'packs'),
      ];
    final groups = guide.values.map<String>((x) => x['group']).toSet();
    final group = pick('group', 'Story'), status = pick('status', 'All');
    final ids = guide.keys.where((id) {
      final x = guide[id];
      return (group == '' || x['group'] == group) &&
          (query.isEmpty ||
              norm(
                '${x["n"]} ${x["text"]} ${x["number"] ?? ""}',
              ).contains(query));
    }).toList();
    bool done(String id) => p.done.contains('z:$game:$id');
    final visible = ids
        .where((id) => status == 'All' || done(id) == (status == 'Completed'))
        .toList();
    return [
      tile(
        'Explore Hyrule',
        'Zoom and select map markers',
        'map:$game',
        icon: Icons.map_outlined,
      ),
      select(
        'Guide section',
        'group',
        choices('All sections', groups),
        first: 'Story',
      ),
      search('Name, region, drop or effect'),
      chips('status', ['All', 'Remaining', 'Completed']),
      if (ids.isNotEmpty)
        meter(ids.where(done).length, ids.length, 'completed'),
      if (visible.isEmpty) empty(),
      for (final id in visible) Builder(builder: (_) => zTile(game, id)),
    ];
  }

  Widget illustration(int number) {
    if (pick('image') != 'show') {
      return OutlinedButton.icon(
        icon: const Icon(Icons.photo_outlined),
        label: Text(
          pick('image') == 'offline'
              ? 'Check Wi-Fi and retry'
              : 'View image online',
        ),
        onPressed: () async {
          try {
            if (packStore == null) return;
            await packStore!.network();
            if (mounted) change(() => filters['image'] = 'show');
          } catch (_) {
            if (mounted) change(() => filters['image'] = 'offline');
          }
        },
      );
    }
    return Image.network(
      'https://api.hyrule-compendium.com/v3/compendium/entry/$number/image?game=$game',
      height: 196,
      fit: BoxFit.contain,
      semanticLabel: a.zelda[game][parts.last]['n'],
      errorBuilder: (_, error, trace) => TextButton(
        onPressed: () => change(() => filters.remove('image')),
        child: const Text('Image unavailable · Reset'),
      ),
    );
  }

  List<Widget> zeldaEntry() {
    final id = parts.last;
    final x = a.zelda[game]?[id];
    if (x == null) return [nextButton('Get guide', 'packs')];
    final xyz = seq(x['xyz']);
    final partner = id.startsWith('Dungeon')
        ? id.replaceFirst('Dungeon', 'CheckPoint')
        : id.startsWith('CheckPoint')
        ? id.replaceFirst('CheckPoint', 'Dungeon')
        : '';
    final materials = obj(
      a.zelda[game],
    ).keys.where((k) => a.zelda[game][k]['fuse'] is num);
    return [
      note(
        '${x["group"]} ${x["number"] == null ? "" : "· #${x["number"]}"}',
        color: amber,
      ),
      titleText(x['n']),
      if (x['number'] case final int number) illustration(number),
      if (x['text'] != '')
        note(x['text'])
      else
        note('No additional details in this snapshot.'),
      if (xyz.isNotEmpty) ...[
        note('East / north / elevation · ${xyz.join(" / ")}'),
        nextButton('Show on map', 'map:$game:$id'),
      ],
      if (game == 'totk' && a.zelda[game][partner] != null)
        zTile(game, partner),
      if (game == 'totk' && x['attack'] is num && x['attack'] > 0) ...[
        heading('Fuse estimate'),
        select('Material', 'material', {
          '': 'Choose a material',
          for (final k in materials) k: a.zelda[game][k]['n'],
        }),
        if (pick('material') != '')
          note(
            '${x["attack"]} + ${a.zelda[game][pick("material")]["fuse"]} = ${x["attack"] + a.zelda[game][pick("material")]["fuse"]} attack',
          ),
        note(
          'Simple base sum only. Special weapon traits, bows and conditional bonuses can change the result.',
        ),
      ],
      toggle('Mark complete', 'Completed'),
      note('Hyrule Compendium · ZeldaMods Object Map · Game Atlas field notes'),
    ];
  }

  List<Widget> hyruleMap() {
    final guide = obj(a.zelda[game]);
    if (guide.isEmpty) return [nextButton('Get guide', 'packs')];
    final initial = parts.length == 3 ? parts.last : '';
    final chosen = pick('point', initial);
    final source = guide[chosen];
    final markers = guide.keys.where((k) => guide[k]['xyz'] != null);
    final group = pick('layer', guide[initial]?['group'] ?? 'Shrines');
    final visible = markers.where((k) => guide[k]['group'] == group);
    final points = <String, Offset>{
      for (final k in visible) k: atlasPoint(guide[k]['xyz']),
    };
    final completed = {
      for (final k in visible)
        if (p.done.contains('z:$game:$k')) k,
    };
    return [
      select(
        'Map layer',
        'layer',
        {for (final id in markers) guide[id]['group']: guide[id]['group']},
        first: group,
        onChange: (_) => filters['point'] = '',
      ),
      note(
        'North up · Pinch to zoom, drag to move. Tap a point below. Gold marks the selection, green marks completed entries.',
      ),
      AspectRatio(
        aspectRatio: 1.25,
        child: InteractiveViewer(
          maxScale: 14,
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (tap) {
                final pos = tap.localPosition / box.maxWidth;
                if (points.isNotEmpty)
                  change(
                    () => filters['point'] = points.keys.reduce(
                      (x, y) =>
                          (points[x]! - pos).distanceSquared <
                              (points[y]! - pos).distanceSquared
                          ? x
                          : y,
                    ),
                  );
              },
              child: CustomPaint(
                size: box.biggest,
                painter: HyrulePlot(points, completed, chosen),
              ),
            ),
          ),
        ),
      ),
      if (source != null) ...[
        zTile(game, chosen),
        note('East / north / elevation · ${source["xyz"].join(" / ")}'),
      ],
      note(
        'Relative position plot · Terrain and paths are omitted. Use the in-game map for navigation.',
      ),
    ];
  }
}

Offset atlasPoint(List xyz) => Offset(.5 + xyz[0] / 10400, .4 - xyz[1] / 10400);

class HyrulePlot extends CustomPainter {
  final Map<String, Offset> points;
  final Set<String> done;
  final String chosen;
  HyrulePlot(this.points, this.done, this.chosen);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = panel);
    final grid = Paint()
      ..color = const Color(0xff254753)
      ..strokeWidth = 1;
    for (int i = 1; i < 10; i++) {
      final step = size.width * i / 10;
      canvas.drawLine(Offset(step, 0), Offset(step, size.height), grid);
      if (i < 8)
        canvas.drawLine(Offset(0, step), Offset(size.width, step), grid);
    }
    final brush = Paint();
    points.forEach(
      (id, pos) => canvas.drawCircle(
        pos * size.width,
        points.length > 300 ? 1.65 : 3,
        brush..color = done.contains(id) ? mint : muted,
      ),
    );
    if (points.containsKey(chosen))
      canvas.drawCircle(points[chosen]! * size.width, 6, brush..color = amber);
  }

  @override
  bool shouldRepaint(HyrulePlot old) => true;
}
