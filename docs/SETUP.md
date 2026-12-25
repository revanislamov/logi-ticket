# Quraşdırma

Son yenilənmə: 2026-12-25

## Harada qalıb
- [x] Area Ticket 1.0.0: tətbiq, admin paneli, server, qaydalar, üç dil, logo
- [x] Vercel (`revan1`, Hobby): https://area-ticket.vercel.app və https://area-ticket-admin.vercel.app
- [x] Release APK: `~/Desktop/area-ticket-1.0.0.apk`
- [x] **Canlıdır (2026-12-25):** qaydalar, indekslər, Firebase açarı Vercel-də (Secret), admin hesabı və Logi Group nümunəsi. Giriş və hər iki API yoxlanıb
- [x] `az.areaticket.app` Firebase-də qeydiyyatdadır. Real telefonda push bildirişi hələ yoxlanmayıb
- [x] Köhnə 0.1.0 APK, GitHub buraxılışı, köhnə 6 hesab və sənədləri silinib
- [x] Vercel MCP qoşulub (`area-ticket`, `area-ticket-admin`)
- [x] GitHub: `revanislamov/logi-ticket`, istifadəçinin qərarı ilə **açıqdır**. Parol və açar heç vaxt commit olunmur
- [x] 1.0.1 ("Parolu unutdum") hər iki saytda canlıdır
- [x] **1.0.2** hər iki saytda canlıdır (2026-12-25): mesajı WhatsApp kimi silmək, işçinin formasında yeni rol, "Başladım"da şəkil və ya yer, loqonu yerləşdirmək, sadə və sakit görünüş, `agy` qeydlərinin düzəlişləri. Flutter 54, server 37 test, Android uçdan-uca test və brauzer yoxlaması keçib. APK: `~/Desktop/area-ticket-1.0.2.apk`. GitHub buraxılışı lazım deyil (istifadəçinin qərarı). Server köhnə APK-dan "Başladım"ı qəbul etmir, telefonlarda 1.0.2 qurulmalıdır
- [ ] Vercel Hobby planı kommersiya üçün deyil, müştəri gələndə Pro lazımdır

## Canlını yenidən qurmaq (yalnız razılıqla)
Bir dəfə edilib. Açar dəyişəndə və ya yeni kompüterdə təkrar lazım olur.
1. Firebase Console → Project settings → Service accounts → Generate new private key. Fayl `~/Downloads`-da qalsın, çata və git-ə düşməsin
2. Canlı parollar `.env.live`-dadır (yaradılıb, git-ə düşmür)
3. `scripts/go-live.sh ~/Downloads/<açar>.json`: qaydalar və indekslər, açar Vercel-ə, admin və Logi Group nümunəsi, yenidən deploy

Skript heç nə silmir. Firebase CLI-də `firebase use live` işlətmə: standart layihə `demo-logi-ticket` qalmalıdır, canlı üçün `--project live` yaz.

Region ölçmə ilə seçilib (istifadəçinin internetindən, median): Frankfurt 67 ms, Varşava 76, Tel-Əviv 125, Dammam 164, Doha 174. Vercel funksiyaları da Frankfurtdadır (`fra1`).
Köhnə `az.logigroup.*` Android app-ları Firebase-də qalıb.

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
scripts/emulators.sh       # Firebase emulyatorları, UI: http://127.0.0.1:4000
scripts/api.sh             # yerli API, port 3737 (3000 başqa layihənindir)
scripts/seed.sh            # admin və Logi Group nümunəsi
flutter run -d chrome                          # tətbiq
flutter run -d chrome -t lib/main_admin.dart   # admin paneli
```
Real telefon (USB debugging açıq):
```
for p in 9099 8080 3737; do adb reverse tcp:$p tcp:$p; done
flutter run --dart-define=EMULATOR_HOST=127.0.0.1
```
`emulator-data/` köhnə quruluşdadır. Qarışsa, qovluğu başqa yerə köçür və `seed.sh`-i təkrar işlət.

## Hesablar və testlər
Parollar `.env.local`-dadır (nümunə: `.env.example`). Hesablar: `admin` (panel); `mudir.logi`, `itlead.logi`, `bastexnik.logi`, `it.logi`, `texnik.logi`, `satis.logi`.
```
flutter test               # vahid və widget testləri
scripts/test-backend.sh    # server və qaydalar, emulators.sh bağlı olmalıdır
scripts/test-e2e.sh        # Android-də tam axın: emulators.sh, api.sh, seed.sh və logi_pixel lazımdır
```
- Pəncərəsiz Android emulyatoru çökürsə: `emulator -avd logi_pixel -no-window -gpu swiftshader_indirect`
- Release APK yalnız ARM üçündür, x86 emulyatorda belə qurulur: `adb install --abi arm64-v8a <apk>`
- Emulyatorun saxta `apiKey`-i "A" + 38 simvol olmalıdır

## Yığmaq və deploy
```
scripts/build-apk.sh                 # telefon üçün APK, canlıya qoşulur
scripts/deploy-web.sh app|admin      # Vercel, yalnız razılıqla
```
- APK hələlik bu kompüterin debug açarı ilə imzalanır. Play Store üçün ayrıca keystore lazımdır
- `server/package.json`-da `jose` 5-ə bağlanıb: 6 yalnız ESM-dir və Vercel-də funksiya açılmır. `server/test/vercel.test.js` bunu yoxlayır

## Claude pluginləri
Yalnız bu layihədə (`.claude/`, git-ə düşmür): `taste-skill`, `hallmark`, `emil`, `huashu-design`, `logo-design`, `impeccable`, `ecc` (yüngül rejim: `ECC_HOOK_PROFILE=minimal`), həmçinin `.claude/skills`-də MengTo (ui, illustration, web-design) və Google Stitch skill-ləri. Stitch API açarı istəyir. Open Design qurulmayıb: ayrıca proqram tələb edir.

Ümumi:
`firebase@firebase` (firebase/agent-skills), `dart-flutter@dart-flutter` (flutter/agent-plugins, Dart MCP daxil), `frontend-design@claude-plugins-official`, Playwright MCP.
