package ph.kamurafield.guide;

import android.app.Activity;
import android.os.Bundle;
import android.os.Build;
import android.webkit.*;
import android.widget.FrameLayout;
import android.view.WindowInsets;
import android.graphics.Insets;
import java.io.*;

public class MainActivity extends Activity {
    private WebView view;
    private static final String ROOT="https://appassets.androidplatform.net/";
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        int ink=0xff0c1a22;
        getWindow().setStatusBarColor(ink);
        getWindow().setNavigationBarColor(ink);
        FrameLayout surface=new FrameLayout(this);
        surface.setBackgroundColor(ink);
        if(Build.VERSION.SDK_INT>=35) fit(surface);
        view=new WebView(this);
        surface.addView(view);
        setContentView(surface);
        view.setBackgroundColor(ink);
        WebSettings settings=view.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowContentAccess(false);
        settings.setAllowFileAccess(false);
        settings.setMediaPlaybackRequiresUserGesture(true);
        view.setWebViewClient(new WebViewClient(){
            @Override public boolean shouldOverrideUrlLoading(WebView v,WebResourceRequest r){return true;}
            @Override public WebResourceResponse shouldInterceptRequest(WebView v,WebResourceRequest r) {
                String url=r.getUrl().toString();
                if(url.startsWith(ROOT)){
                    String file=url.substring(ROOT.length());
                    if(file.matches("[a-z]+[.](html|js|webp|css)")){
                        String mime=file.endsWith("js")?"application/javascript":file.endsWith("css")?"text/css":file.endsWith("webp")?"image/webp":"text/html";
                        try{return new WebResourceResponse(mime,file.endsWith("webp")?null:"UTF-8",getAssets().open(file));}
                        catch(IOException ignored){}
                    }
                }
                return new WebResourceResponse("text/plain","UTF-8",null);
            }
        });
        view.loadUrl(ROOT+"index.html");
    }
    private void fit(FrameLayout surface){
        surface.setOnApplyWindowInsetsListener((v,insets)->{
            Insets bar=insets.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout()|WindowInsets.Type.ime());
            v.setPadding(bar.left,bar.top,bar.right,bar.bottom);
            return WindowInsets.CONSUMED;
        });
    }
    @Override public void onBackPressed() {
        view.evaluateJavascript("window.goBack ? goBack() : false", result->{if(!"true".equals(result))finish();});
    }
    @Override protected void onDestroy(){view.destroy();super.onDestroy();}
}
