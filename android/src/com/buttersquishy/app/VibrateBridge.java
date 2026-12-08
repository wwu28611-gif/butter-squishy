package com.buttersquishy.app;

import android.content.Context;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.webkit.JavascriptInterface;

/** Android WebView ignores navigator.vibrate, so the page calls this bridge instead. */
public class VibrateBridge {
    private final Context context;

    public VibrateBridge(Context context) {
        this.context = context.getApplicationContext();
    }

    @JavascriptInterface
    public void vibrate(int ms) {
        Vibrator v = (Vibrator) context.getSystemService(Context.VIBRATOR_SERVICE);
        if (v == null || !v.hasVibrator() || ms <= 0) return;
        if (Build.VERSION.SDK_INT >= 26) {
            v.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE));
        } else {
            v.vibrate(ms);
        }
    }
}
