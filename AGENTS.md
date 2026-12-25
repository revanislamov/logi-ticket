# Area Ticket: agent qaydaları

Bu fayl Claude Code və Antigravity CLI (`agy`) üçün ortaq qaydadır. `CLAUDE.md` bunu import edir.

## Layihə
Area Ticket: texniki xidmət şirkətləri (IT, yanğın, lift, kamera və s.) üçün tapşırıq tətbiqi. Android + web, Flutter + Firebase + Vercel.

- Bir baza, çox şirkət: hər şirkət yalnız öz məlumatını görür. Logi Group nümunə şirkətidir
- Rolun adını şirkət yazır, səlahiyyəti 4 səviyyədəndir: Rəhbər, Qrup başçısı, İşçi, Satış
- Giriş: istifadəçi adı + parol (`elvin.logi`). Qeydiyyat səhifəsi yoxdur
- Tapşırıq axını: Yeni → Ofisdən çıxdım → Başladım → Bitdi (qeyd) / Bitmədi (səbəb məcburi)
- `lib/main.dart` tətbiq, `lib/main_admin.dart` admin paneli, `server/` Vercel API-si
- Bütün yazılar API-dən keçir (`POST /api/<əməliyyat>`), client Firestore-u yalnız oxuyur. Yeganə istisna: öz bildirişini oxunmuş etmək

Qərarlar: `docs/PLAN.md`. Vəziyyət: `docs/SETUP.md`.

## Dəyişməz qaydalar
1. İstifadəçi ilə Azərbaycan dilində, qısa danış.
2. Service account, `.env`, keystore, token git-ə düşmür. Commit-dən əvvəl `git diff --cached --name-only` ilə bax.
3. İnkişaf yalnız Firebase Emulator Suite-də gedir. Canlı layihəyə yazma və deploy yalnız istifadəçi razılığı ilə.
4. Blaze planı aktivləşdirilmir, mövcud Firebase layihələrinə toxunulmur, heç nə soruşmadan silinmir.
5. `sudo`, brauzer girişi və parol tələb edən əmri istifadəçi özü işlədir.
6. Yalnız rəsmi mənbələrdən paket və plugin. Başqası üçün adı və mənbəyi göstər, soruş.
7. GitHub-a push yalnız istifadəçi razılığı ilə.
8. `--dangerously-skip-permissions` istifadə olunmur.

## Kod
- Feature-first: `lib/features/<ad>/{data,domain,presentation}`, ortaq hissə `lib/core/`
- State: Riverpod. Naviqasiya: go_router. Bütün mətnlər `lib/l10n/app_{az,ru,en}.arb` fayllarındadır, üç dil birlikdə yenilənir
- Rəng, ölçü və şrift yalnız theme-dən gəlir, widget içində sabit rəng yazılmır. Bax: `docs/DESIGN.md`
- Toxunma sahəsi min. 48dp. Status həmişə rəng + ikon + mətn
- Commit-dən əvvəl `flutter analyze` və `flutter test` xətasız keçir

## agy-nin işi
- SVG ikonlar, illüstrasiya, ikinci rəy, Claude limitə çatanda davam etmək
- `scripts/agy.sh` ilə işə düşür, ayrıca worktree-də `agy/<ad>` branch-ında işləyir
- `main`-ə özü commit və ya merge etmir. Nəticəni Claude yoxlayır, sonra birləşdirir
