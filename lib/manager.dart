part of 'main.dart';

extension Manager on _ReaderState {
  Future<void> manage(String operation, Future<void> Function() work) async {
    if (busy != null) return;
    change(() {
      busy = operation;
      transfer = 0;
      feedback = null;
    });
    try {
      await work();
    } catch (e) {
      feedback = e is SocketException && e.message == 'Wi-Fi required'
          ? 'Connect to Wi-Fi or disable Wi-Fi only.'
          : 'Could not complete the request. Check your connection and release availability. Existing guides are still available.';
    } finally {
      if (mounted) change(() => busy = null);
    }
  }

  List<Widget> manager() {
    final store = packStore;
    if (store == null) return [note('Device storage unavailable.')];
    String size(int bytes) => '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
    return [
      titleText('Offline storage'),
      note(
        'Pokémon and Monster Hunter are included. Removing an update restores the bundled version. Your progress stays on this device.',
      ),
      SwitchListTile(
        title: const Text('Wi-Fi only'),
        value: store.wifiOnly,
        onChanged: busy != null
            ? null
            : (value) => manage('wifi', () async {
                final f = store.file('mobile');
                if (value) {
                  if (await f.exists()) await f.delete();
                } else {
                  await f.create();
                }
                store.wifiOnly = value;
              }),
      ),
      FilledButton.icon(
        onPressed: busy != null ? null : () => manage('refresh', store.refresh),
        icon: const Icon(Icons.sync),
        label: const Text('Check GitHub for downloads'),
      ),
      if (busy == 'refresh') const LinearProgressIndicator(),
      if (feedback != null) note(feedback!, color: amber),
      for (final e in packNames.entries) ...[
        heading(e.value),
        if (store.sizes[e.key] != null)
          note('Installed · ${size(store.sizes[e.key]!)}', color: mint)
        else
          note(
            ['field', 'gear'].contains(e.key)
                ? 'Using bundled data'
                : 'Optional download',
          ),
        if (busy == e.key) ...[
          LinearProgressIndicator(value: transfer),
          TextButton(
            onPressed: () => store.paused = true,
            child: const Text('Pause download'),
          ),
        ] else
          Wrap(
            spacing: 12,
            children: [
              if (store.catalog[e.key] != null)
                if (store.catalog[e.key]['sha'] == store.hashes[e.key])
                  note('Up to date')
                else
                  FilledButton.tonal(
                    onPressed: busy != null
                        ? null
                        : () => manage(
                            e.key,
                            () => store.install(a, e.key, (v) {
                              if (mounted) change(() => transfer = v);
                            }),
                          ),
                    child: Text(
                      '${store.file("${e.key}.partial").existsSync()
                          ? "Resume"
                          : store.sizes.containsKey(e.key)
                          ? "Update"
                          : "Download"} · ${size(store.catalog[e.key]["size"])}',
                    ),
                  ),
              if (store.sizes.containsKey(e.key) ||
                  store.file('${e.key}.partial').existsSync())
                TextButton(
                  onPressed: busy != null
                      ? null
                      : () => manage('remove', () => store.remove(a, e.key)),
                  child: const Text('Remove'),
                ),
            ],
          ),
      ],
      note(
        'Downloads pause when you leave. Check for downloads again to resume. If a new version is available the transfer starts over.',
      ),
    ];
  }
}
