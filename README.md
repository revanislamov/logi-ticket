# Logi Ticket

Logi Group üçün daxili tapşırıq tətbiqi (Android + web). Flutter + Firebase.

```
scripts/emulators.sh            # Firebase emulyatorları, UI: http://127.0.0.1:4000
scripts/seed.sh                 # test hesabları (.env.local lazımdır)
flutter run -d chrome           # web
flutter emulators --launch logi_pixel && flutter run -d emulator-5554
```

Quraşdırma: [docs/SETUP.md](docs/SETUP.md). Dizayn: [docs/DESIGN.md](docs/DESIGN.md). Qaydalar: [AGENTS.md](AGENTS.md).
