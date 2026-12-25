# Tapşırıq: "Area Ticket" loqosu (SVG)

Area Ticket: texniki xidmət şirkətləri (IT, yanğın sistemi, kondisioner, lift, kamera) üçün tapşırıq tətbiqi. Rəhbər tapşırıq verir, usta ünvana gedir, işi bitirib şəkil göndərir.

3 fərqli ideya çək, hər biri ayrı fayl: `assets/brand/drafts/logo-1.svg`, `logo-2.svg`, `logo-3.svg`.

İdeya istiqamətləri:
1. Bilet/talon forması (yanları kəsik) və içində "A" hərfi
2. Xəritə nöqtəsi ilə biletin birləşməsi
3. Sahə (area) çərçivəsinin küncləri və içində təsdiq işarəsi

Texniki tələblər:
- `viewBox="0 0 512 512"`, yalnız işarə, yazı və `<text>` yoxdur
- Fon şəffafdır (fon düzbucaqlısı çəkmə)
- Yalnız bir rəng: `#C8F53B`. İkinci ton lazımdırsa, `#0B0B0C` ilə kəsik kimi. Qradiyent, kölgə, filtr, şəkil, script yoxdur
- Şəkil 64–448 sahəsində, ortada, həndəsi dəqiq, simmetrik
- 24×24 px ölçüdə də aydın oxunmalıdır: nazik xətt yoxdur, ən nazik hissə 36 vahid
- Hər fayl 2 KB-dan kiçik, təmiz `<path>`/`<rect>`/`<circle>`
- Mövcud heç bir loqoya oxşamasın

Başqa fayla toxunma, commit etmə. Sonda hər ideyanı bir cümlə ilə izah et.

**Vacib:** terminal əmri işlətmə (mkdir, cat və s. daxil), icazəsi yoxdur və iş dayanır. Faylları yalnız fayl yazma aləti ilə yarat, qovluq özü yaranır. Yaza bilməsən, 3 SVG-nin tam kodunu cavabda ayrıca ```svg blokları ilə ver.
