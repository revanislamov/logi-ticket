# Logi Group Ticket: agent qaydaları

Bu fayl Claude Code və Antigravity CLI (`agy`) üçün ortaq qaydadır. `CLAUDE.md` bunu import edir.

## Layihə
Logi Group (IT və yanğın sistemləri) üçün daxili tapşırıq tətbiqi. Android + web, Flutter + Firebase.

- Rollar: Müdir (superadmin), IT Lead, Texniklərin başçısı, IT, Texnik, Satış
- Hesabı yalnız müdir açır, qeydiyyat səhifəsi yoxdur
- Task axını: Yeni → Ofisdən çıxdım → Başladım → Bitdi (qeyd məcburi) / Qaldı (səbəb məcburi)
- Hər taskın içində çat var

**Cari mərhələ (2026-12-25):** layihə hər şirkət üçün **Area Ticket**-ə çevrilir. Əvvəl suallar bitir, plan təsdiqlənir, sonra logo, dizayn və kod. Bax: `docs/PLAN.md`. Yuxarıdakı Logi təsviri mövcud kodu göstərir.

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
- State: Riverpod. Naviqasiya: go_router. Bütün mətnlər `lib/l10n/app_az.arb` faylındadır
- Rəng, ölçü və şrift yalnız theme-dən gəlir, widget içində sabit rəng yazılmır. Bax: `docs/DESIGN.md`
- Toxunma sahəsi min. 48dp. Status həmişə rəng + ikon + mətn
- Commit-dən əvvəl `flutter analyze` və `flutter test` xətasız keçir

## agy-nin işi
- SVG ikonlar, illüstrasiya, ikinci rəy, Claude limitə çatanda davam etmək
- `scripts/agy.sh` ilə işə düşür, ayrıca worktree-də `agy/<ad>` branch-ında işləyir
- `main`-ə özü commit və ya merge etmir. Nəticəni Claude yoxlayır, sonra birləşdirir
