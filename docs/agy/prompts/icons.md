Bu qovluqda bir Flutter layihəsi var. Əvvəl AGENTS.md faylını oxu.

Tapşırıq: `assets/icons/` qovluğunda 6 ədəd SVG ikon yarat. Başqa heç bir faylı dəyişmə, commit etmə, terminal əmri işlətmə.

Fayllar:
- fire_system.svg: yanğın sistemi (alov və ya tavan detektoru, 24px-də aydın oxunan)
- camera.svg: müşahidə kamerası (divar kamerası, foto aparat yox)
- cable.svg: şəbəkə kabeli və konnektor
- server.svg: server şkafı, iki blok, indikator nöqtələri
- network.svg: bir mərkəzdən üç nöqtəyə qoşulan şəbəkə
- checkup.svg: texniki baxış (siyahı lövhəsi və təsdiq işarəsi)

Hamısı üçün eyni qaydalar:
- `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">`
- Şəkil 2..22 sahəsində qalır, vizual olaraq mərkəzdədir
- Yalnız path, circle, rect, line, polyline. Fill yoxdur, indikator nöqtəsi sıfır uzunluqlu xətt kimi çəkilir
- style, class, id, script, transform, mask, gradient, text, xarici link yoxdur
- Detallar arasında ən azı 2 vahid boşluq, ikon başına ən çox 6 element

Sonda yaratdığın faylların siyahısını və hər birinin qısa izahını Azərbaycan dilində yaz.
