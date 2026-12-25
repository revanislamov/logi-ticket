# Dizayn sistemi

Kim üçün: obyektdə işləyən işçi (günəş, əlcək, tələsik) və ofisdə işi bölən rəhbər.
İstinad: `docs/design/template-ibank/` (yalnız bu kompüterdə). Kod: `lib/core/theme/app_colors.dart`, `app_theme.dart`.

## Əsas qaydalar
1. **Parlaq limon ekranda bir yerdədir: əsas addım** (və kiçik sayğac). Üstündəki mətn həmişə qaradır. Seçilmiş bənd, öz mesajım və vurğulu xana sakit limondur (`accentSoft`). İkonlar limon deyil.
2. **Status = rəng + ikon + mətn.** Heç vaxt yalnız rəng.
3. **Kart biletdir:** yanlarda kəsik, ortada qırıq xətt (`TicketCard`). Bu forma yalnız tapşırıq üçündür.
4. Bir tünd tema var, açıq tema yoxdur. Fon tam qara deyil, kömür rəngidir: ağ yazı ilə qara fonun kəskin fərqi gözü yorur.
5. **Kart və menyu şəffafdır**, arxasında iki zəif işıq görünür (`Backdrop`). Yalnız üzən menyu bulanıqdır (`BackdropFilter`), çünki siyahı onun altından keçir. Pəncərə, dialoq və şəklin üstündəki düymə şəffaf deyil (`sheet`).
6. **Tapşırığın yazısı sakitdir:** `titleSmall`, 17 / 400, `inkSoft`. Tam ağ və qalın yazı gözü yorur (istifadəçinin rəyi, 1.0.2).

## Rənglər
| Token | Kod | İşi |
|---|---|---|
| canvas | `#121316` | ekran fonu |
| glowWarm, glowCool | `#181B15`, `#161A20` | fondakı zəif işıq |
| surface | ağ 6% | şəffaf kart |
| surfaceHigh | ağ 9% | giriş sahəsi, seçilməmiş çip, dairəvi düymə |
| edge | ağ 10% | kartın nazik kənarı |
| nav | `#1D1E22` 80% | üzən menyu |
| sheet | `#1A1B1E` | pəncərə və dialoq |
| ink | `#E8E8EC` | başlıq, düymə, ikon |
| inkSoft | `#CDCDD4` | tapşırıq və uzun mətn |
| inkMuted | `#BEBEC6` | ikinci dərəcəli mətn |
| outline | `#7C7C86` | sahə çərçivəsi |
| accent | `#BFE552` | əsas düymə, sayğac |
| accentSoft, onAccentSoft | `#283019`, `#D3E99A` | seçilmiş bənd, öz mesajım; üstündəki mətn |
| danger | `#FFA69B` | təcili və gecikmiş |

| Status | İkon | Fon / mətn |
|---|---|---|
| Yeni | inbox | `#303035` / `#E8E8EC` |
| Yolda | maşın | `#123C61` / `#D6EAFC` |
| İşdə | açar | `#543A08` / `#FFE9B8` |
| Bitdi | təsdiq | `#16482B` / `#D3F4DE` |
| Bitmədi | pauza | `#5B1C45` / `#FCDDEE` |

Kontrastı `test/theme_test.dart` (şəffaf kartı fonla birlikdə), ölçü və daşmanı `test/layout_test.dart` yoxlayır.

## Şrift
Onest (OFL, `assets/fonts/`): `ə` və kiril hərfləri var. Başlıq 34 / 500, bölmə 24 / 500, şəxs və bölmə adı 19 / 500, tapşırıq 17 / 400, mətn 16 və 15 / 400, düymə 17 / 600, ən kiçik 13.

## Ölçü
- Əsas düymə 60dp, digər düymə və menyu 56dp, heç nə 48dp-dən kiçik deyil
- Kart radiusu 24, giriş sahəsi 16, düymə və çip kapsul. Yan boşluq 16
- Bir sətirdə bir fikir: məlumat cədvəli "ad: dəyər" sətirləridir, menyu düz siyahıdır, başlıq 24-dür
- İşçiyə öz adı göstərilmir, xəritə və zəng sürüşdürmədən görünür
- Geniş ekranda tapşırıqlar iki sütundur, məzmun ən çox 1120dp

## Logo
`docs/design/brand/mark.svg` və `assets/brand/mark.svg`: bilet və xəritə nişanı bir formada. Şirkətin öz loqosu yüklənəndə yuxarı solda onun yerinə çıxır. Loqo `LogoEditor`-da kvadrata yerləşdirilir: kənar boşluq özü kəsilir, sürüşdürmək, böyütmək və fon seçmək olur, nəticə 256×256 PNG-dir. İşarənin öz rəngi `#C8F53B` qalır.

## Mətn
Düymə nə edəcəyini deyir ("Ofisdən çıxdım"). Bütün mətnlər `lib/l10n/app_{az,ru,en}.arb`-dədir.
