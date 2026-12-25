# Dizayn sistemi

Kim üçün: obyektdə işləyən işçi (günəş, əlcək, tələsik) və ofisdə işi bölən rəhbər.
İstinad: `docs/design/template-ibank/` (yalnız bu kompüterdə). Kod: `lib/core/theme/app_colors.dart`, `app_theme.dart`.

## Əsas qaydalar
1. **Limon yaşılı yalnız əsas addım və seçilmiş bənddir.** Üstündəki mətn həmişə qaradır.
2. **Status = rəng + ikon + mətn.** Heç vaxt yalnız rəng.
3. **Kart biletdir:** yanlarda kəsik, ortada qırıq xətt (`TicketCard`). Bu forma yalnız tapşırıq üçündür.
4. Bir tünd tema var, açıq tema yoxdur.

## Rənglər
| Token | Kod | İşi |
|---|---|---|
| canvas | `#0B0B0C` | ekran fonu |
| surface | `#18181A` | kart, menyu |
| surfaceHigh | `#252528` | giriş sahəsi, seçilməmiş çip |
| ink | `#FFFFFF` | mətn |
| inkMuted | `#B9B9C0` | ikinci dərəcəli mətn |
| outline | `#7C7C86` | sahə çərçivəsi |
| accent | `#C8F53B` | əsas düymə, seçilmiş bənd |
| danger | `#FF9B8F` | təcili və gecikmiş |

| Status | İkon | Fon / mətn |
|---|---|---|
| Yeni | inbox | `#38383D` / `#FFFFFF` |
| Yolda | maşın | `#123C61` / `#D6EAFC` |
| İşdə | açar | `#543A08` / `#FFE9B8` |
| Bitdi | təsdiq | `#16482B` / `#D3F4DE` |
| Bitmədi | pauza | `#5B1C45` / `#FCDDEE` |

Kontrastı `test/theme_test.dart`, ölçü və daşmanı `test/layout_test.dart` yoxlayır.

## Şrift
Onest (OFL, `assets/fonts/`): `ə` və kiril hərfləri var. Başlıq 34 / 500, bölmə 24 / 500, kart başlığı 19 / 500, mətn 16 və 15 / 400, düymə 17 / 600, ən kiçik 13.

## Ölçü
- Əsas düymə 60dp, digər düymə və menyu 56dp, heç nə 48dp-dən kiçik deyil
- Kart radiusu 24, giriş sahəsi 16, düymə və çip kapsul. Yan boşluq 16
- Geniş ekranda tapşırıqlar iki sütundur, məzmun ən çox 1120dp

## Logo
`docs/design/brand/mark.svg` və `assets/brand/mark.svg`: bilet və xəritə nişanı bir formada. Şirkətin öz loqosu yüklənəndə yuxarı solda onun yerinə çıxır.

## Mətn
Düymə nə edəcəyini deyir ("Ofisdən çıxdım"). Bütün mətnlər `lib/l10n/app_{az,ru,en}.arb`-dədir.
