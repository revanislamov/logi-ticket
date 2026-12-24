# Quraşdırma

Son yenilənmə: 2026-12-24

## Harada qalıb
- [x] Flutter, Chromium, scrcpy, firebase-tools, flutterfire, pluginlər
- [x] Firebase emulyatorları, bağlı qaydalar, web Firestore sınağı
- [x] Dizayn sistemi, SVG ikonlar, nümunə ekran (Chromium)
- [x] Android lisenziyası, SDK paketləri, `logi_pixel`, `flutter doctor -v` təmiz
- [x] Android emulyatorda nümunə ekran və Firestore sınağı
- [x] `firebase login`
- [x] Canlı layihə `logi-ticket-az-a272f` (Spark), Android və web app-ları qeydiyyatdadır
- [x] Firestore bazası: `europe-west3` (Frankfurt), pulsuz limit. Qayda yüklənməyib, standart olaraq hər şey bağlıdır
- [x] Android paket adı: `az.logigroup.ticket`
- GitHub: istifadəçi push istəmir (2026-12-24), kod yalnız bu kompüterdədir

Region ölçmə ilə seçilib (istifadəçinin internetindən, median): Frankfurt 67 ms, Varşava 76, Tel-Əviv 125, Dammam 164, Doha 174. Functions da `europe-west3`-də olmalıdır.
Köhnə `az.logigroup.logi_ticket` Android app-ı Firebase-də qalıb, istifadə olunmur.

## Alətlərin yeri
| Alət | Yer |
|---|---|
| Flutter 3.50.4 stable | `~/development/flutter` |
| Android SDK | `~/Android/Sdk` |
| firebase-tools 16.0.1 | `~/.npm-global` |
| flutterfire_cli 1.5.0 | `~/.pub-cache/bin` |
| scrcpy, chromium | pacman |

PATH iki yerdədir: `~/.zshrc` (sonda, "logi-ticket" bloku) və `~/.config/fish/conf.d/flutter-android.fish`.
Sistemin standart Java-sı 17-dir (Android build). Firestore emulyatoru JDK 25 istəyir, onu `scripts/emulators.sh` özü seçir.

## Android SDK-nı yenidən qurmaq
Əvvəl `scripts/android-licenses.sh`, sonra:
```
sdkmanager "platform-tools" "emulator" "platforms;android-36" "build-tools;36.0.0" \
  "ndk;28.2.13676358" "system-images;android-36;google_apis;x86_64"
avdmanager create avd -n logi_pixel -d pixel_8 -k "system-images;android-36;google_apis;x86_64"
flutter doctor -v
```

## Canlı Firebase
- Debug və profile yalnız emulyatora (`demo-logi-ticket`), release canlı layihəyə qoşulur
- `flutterfire configure` yenidən işlədilsə, `google-services.json` və Gradle dəyişikliklərini geri qaytar: emulyator rejimi ilə toqquşur
- Firebase CLI-də canlı layihənin adı `live`-dır, standart layihə `demo-logi-ticket` qalır. Deploy yalnız razılıqla

## Gündəlik iş
```
scripts/emulators.sh       # UI: http://127.0.0.1:4000
flutter run -d chrome
```
Real telefon (USB debugging açıq):
```
for p in 9099 5001 8080 9199; do adb reverse tcp:$p tcp:$p; done
flutter run --dart-define=EMULATOR_HOST=127.0.0.1
scrcpy
```

## Firestore sınağı
`flutter run -t tool/firestore_smoke.dart` emulyatora yazıb oxuyur. Qaydalar bağlı olduğu üçün `permission-denied` düzgün nəticədir.
Yazını yoxlamaq üçün `firebase/firestore.rules`-a müvəqqəti `match /_smoke/{id} { allow read, write: if true; }` əlavə et, sonra sil.

## Claude pluginləri
`firebase@firebase` (firebase/agent-skills), `dart-flutter@dart-flutter` (flutter/agent-plugins, Dart MCP daxil), `frontend-design@claude-plugins-official`, Playwright MCP.
