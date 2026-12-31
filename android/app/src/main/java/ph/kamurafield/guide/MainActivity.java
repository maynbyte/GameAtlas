package ph.kamurafield.guide;

import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.os.Handler;
import android.os.Looper;
import android.webkit.*;
import java.io.File;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONTokener;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private final Handler main = new Handler(Looper.getMainLooper());
    private WebView legacy;
    private static final String ORIGIN = "https://appassets.androidplatform.net/index.html";

    @Override public void configureFlutterEngine(FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "atlas/local")
            .setMethodCallHandler((call, reply) -> {
                switch (call.method) {
                    case "directory": reply.success(getFilesDir().getAbsolutePath()); break;
                    case "wifi":
                        android.net.ConnectivityManager cm = getSystemService(android.net.ConnectivityManager.class);
                        android.net.NetworkCapabilities network = cm.getNetworkCapabilities(cm.getActiveNetwork());
                        reply.success(network != null && network.hasTransport(android.net.NetworkCapabilities.TRANSPORT_WIFI));
                        break;
                    case "load": storage(null, reply); break;
                    case "store": storage((String) call.arguments, reply); break;
                    case "legacy": readLegacy(reply); break;
                    default: reply.notImplemented();
                }
            });
    }

    // One serialized writer and one atomic row. A missing row means import is pending.
    private void storage(String value, MethodChannel.Result reply) {
        worker.execute(() -> {
            File file = getDatabasePath("atlas.db");
            file.getParentFile().mkdirs();
            try (SQLiteDatabase db = SQLiteDatabase.openOrCreateDatabase(file, null)) {
                db.execSQL("CREATE TABLE IF NOT EXISTS progress (id INTEGER PRIMARY KEY, data TEXT NOT NULL)");
                if (value != null) {
                    db.execSQL("INSERT OR REPLACE INTO progress VALUES (1, ?)", new Object[]{value});
                    main.post(() -> reply.success(null));
                } else {
                    try (Cursor c = db.rawQuery("SELECT data FROM progress WHERE id=1", null)) {
                        String data = c.moveToFirst() ? c.getString(0) : null;
                        main.post(() -> reply.success(data));
                    }
                }
            } catch (Exception e) {
                main.post(() -> reply.error("storage", "Could not access local progress.", null));
            }
        });
    }

    // Only upgrades without a SQLite record need the old origin. No page from the
    // network, JavaScript interface, or user-supplied script is ever loaded.
    private void readLegacy(MethodChannel.Result reply) {
        try {
            android.content.pm.PackageInfo info = getPackageManager().getPackageInfo(getPackageName(), 0);
            if (info.firstInstallTime == info.lastUpdateTime) {
                reply.success(null);
                return;
            }
            final WebView view = new WebView(this);
            legacy = view;
            WebSettings settings = view.getSettings();
            settings.setDomStorageEnabled(true);
            settings.setJavaScriptEnabled(true);
            settings.setAllowContentAccess(false);
            settings.setAllowFileAccess(false);
            settings.setBlockNetworkLoads(true);
            view.setWebViewClient(new WebViewClient() {
                @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { return true; }
                @Override public void onPageFinished(WebView v, String url) {
                    if (legacy != v || !ORIGIN.equals(url)) return;
                    v.evaluateJavascript("JSON.stringify({atlas2:localStorage.getItem('atlas2'),hunter:localStorage.getItem('hunter')})", raw -> {
                        if (legacy != v) return;
                        try {
                            Object decoded = new JSONTokener(raw).nextValue();
                            finishImport(reply, decoded instanceof String ? (String) decoded : null);
                        } catch (Exception e) { finishImport(reply, null); }
                    });
                }
            });
            main.postDelayed(() -> { if (legacy == view) finishImport(reply, null); }, 10000);
            view.loadDataWithBaseURL(ORIGIN, "<!doctype html><title>Import</title>", "text/html", "UTF-8", ORIGIN);
        } catch (Exception e) { finishImport(reply, null); }
    }

    private void finishImport(MethodChannel.Result reply, String value) {
        if (legacy != null) {
            legacy.destroy();
            legacy = null;
        }
        if (value == null) reply.error("legacy", "Could not read previous saves. Check Android System WebView.", null);
        else reply.success(value);
    }

    @Override protected void onDestroy() {
        if (legacy != null) { legacy.destroy(); legacy = null; }
        worker.shutdown();
        super.onDestroy();
    }
}
