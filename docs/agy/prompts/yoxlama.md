# Tapşırıq: Area Ticket-i müstəqil test et (yalnız yoxlama)

Area Ticket texniki xidmət şirkətləri üçün Flutter tətbiqidir (Android + web), server `server/` qovluğundadır. Əvvəl `AGENTS.md` və `docs/DESIGN.md` faylını oxu. Sən ikinci gözsən: işləməyən, səhv və istifadəçini çaşdıran yerləri tap.

## Nəyə bax
1. **Mesaj silmək, WhatsApp kimi.** `server/src/chats.js` (`deleteMessages`), `lib/features/chats/`. Hamıdan sil / Məndən sil, bir neçə mesajı seçmək, iz ("Bu mesaj silindi"), icazələr, söhbət siyahısı və bildirişdəki surət.
2. **Loqonu yerləşdirmək.** `lib/features/company/domain/logo_frame.dart`, `lib/features/company/presentation/{logo_editor,company_settings,company_logo}.dart`. Enli, hündür, şəffaf, ağ, tünd fonlu, çox kiçik və foto kimi loqolar.
3. **Mobil görünüş.** `docs/agy/shots/*.png` şəkillərinə bax (`isci-*` işçi, `mudir-*` rəhbər, telefon ölçüsü; `logo-*` loqo pəncərəsi). İşçi obyektdə, əlcəkdə, tələsikdir. Nə artıqdır, nə çatmır, göz nədə yorulur?
4. **"Buna oxşar başqa şeylər."** Başqa ekranlarda eyni tipli çatışmazlıqlar: yükləmə vaxtı yanlış mətn, xətanın görünməməsi, geri qaytarılmayan əməliyyatın soruşulmaması, dar ekranda daşma.

## Cavab
Azərbaycan dilində, ən ağırdan yüngülə siyahı, ən çox 15 bənd. Hər bənd:
- `fayl:sətir` və ya şəklin adı
- konkret addım → nə alınır → nə olmalıdır
- ağırlıq: ağır / orta / yüngül, əminlik: əmin / ehtimal

Kodda görmədiyin problemi yazma, təxmin edirsənsə "ehtimal" yaz. Zövq məsələsini ayrıca, sonda, ən çox 5 bənd.

**Vacib:** heç bir faylı dəyişmə, commit etmə, terminal əmri işlətmə (icazəsi yoxdur və iş dayanır). Faylları yalnız oxuma aləti ilə aç, cavabı mətn kimi ver.
