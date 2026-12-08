# 鹹奶油捏捏模擬器

3D 鹹奶油捏捏網頁遊戲。直接用手機或電腦瀏覽器打開就能玩：

https://wwu28611-gif.github.io/butter-squishy/

## Android APK

直接下載安裝：[butter-squishy.apk](butter-squishy.apk)（Android 7.0 以上，需允許「安裝未知來源的應用程式」）。

APK 內已附 three.js 和 cannon.js，沒網路也能玩（只有字型需要網路，離線時會改用系統字型）。

自己重新打包（需要 JDK 17+ 和 Android SDK 的 `platforms;android-34`、`build-tools;34.0.0`）：

```bash
ANDROID_HOME=/path/to/android-sdk ./android/build.sh
```

產出在 `android/build/butter-squishy.apk`。
