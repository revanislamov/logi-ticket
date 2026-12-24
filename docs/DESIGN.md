# Dizayn sistemi

Kim üçün: obyektdə işləyən texnik (günəş, əlcək, tələsik) və ofisdə işi bölən rəhbər.
İstiqamət `reference.png`-dən gəlir: iri yuvarlaq kartlar, iri nazik başlıqlar, pastel fonlar, üzən menyu, həftə və saat xətti. Rəng, şrift və quruluş Logi Group-a məxsusdur.

Kod: `lib/core/theme/logi_colors.dart`, `lib/core/theme/logi_theme.dart`. Nümunə ekran: tətbiqin `/` səhifəsi.

## Üç əsas qayda
1. **Qırmızı yalnız növbəti addımdır.** Bir ekranda bir qırmızı düymə. Xəta və status üçün qırmızı işlənmir.
2. **Qara seçilmiş vəziyyətdir:** gün, menyu bəndi. Tünd temada ağ olur.
3. **Status = rəng + ikon + mətn.** Heç vaxt yalnız rəng.

## Rənglər
| Token | Açıq | Tünd | İşi |
|---|---|---|---|
| canvas | `#E6E9ED` | `#15181D` | ekran fonu (brend bozu) |
| surface | `#FFFFFF` | `#23272E` | menyu, panel, giriş sahəsi |
| ink | `#15181D` | `#F3F5F7` | mətn, ikon |
| inkMuted | `#4A515C` | `#BAC1CB` | ikinci dərəcəli mətn |
| outline | `#7A828E` | `#8A929E` | sahə çərçivəsi |
| cable | `#B4BBC6` | `#505864` | saat xəttindəki kabel |
| action | `#CA3438` | `#CA3438` | əsas addım düyməsi |

`action` loqodakı əsas qırmızıdır. Loqodakı ikinci, açıq qırmızı (`#ED3237`) ağ mətnlə 4.5:1 vermir, ona görə yalnız loqoda qalır.

## Loqo
- `LogiLogo` (`lib/core/widgets/logi_logo.dart`): tünd fonda orijinal, açıq fonda yazısı `ink` rəngində variant
- Orijinal: `docs/design/brand/logo-original.png`. Tətbiq ikonu və favicon `docs/design/brand/mark.svg`-dən yığılıb
- Rəngli və ya status kartının üstünə qoyulmur

## Statuslar
| Status | İkon | Açıq (fon / mətn) | Tünd (fon / mətn) |
|---|---|---|---|
| Yeni | inbox | `#D3D9E1` / `#242B35` | `#39414C` / `#EEF1F4` |
| Yolda | maşın | `#BFDCF6` / `#08355C` | `#123C61` / `#D6EAFC` |
| İşdə | açar | `#FBDC92` / `#4A2E00` | `#543A08` / `#FFE9B8` |
| Bitdi | təsdiq | `#BDE6CA` / `#0B3F22` | `#16482B` / `#D3F4DE` |
| Qaldı | pauza | `#F3C5DE` / `#610B42` | `#5B1C45` / `#FCDDEE` |

Kontrast (`test/theme_test.dart` yoxlayır): status və əsas mətn ən azı 7:1, düymə mətni 4.5:1, sahə çərçivəsi 3:1.

## Şrift
Onest (OFL, `assets/fonts/`). Urbanist və Figtree-də `ə`, `Ə`, Manrope-da `Ə` yoxdur, ona görə seçilmədi.

| Stil | Ölçü / çəki | Yer |
|---|---|---|
| displayMedium | 42 / 300 | ekranın başlığı |
| headlineMedium | 28 / 300 | bölmə |
| titleLarge | 22 / 400 | kart başlığı, gün rəqəmi |
| titleMedium | 17 / 500 | saat, qısa başlıq |
| bodyLarge, bodyMedium | 17, 15 / 400 | mətn |
| labelLarge | 18 / 600 | düymə |
| labelMedium, labelSmall | 14 / 600, 13 / 500 | status, gün adı |

## Ölçü
- Əsas addım düyməsi 68dp, digər düymə və menyu 56dp. Heç nə 48dp-dən kiçik deyil
- Kart radiusu 32, giriş sahəsi 20, düymə və status kapsul
- Yan boşluq 12: 360dp ekranda həftənin hər gününə tam 48dp düşür
- 840dp-dən geniş ekranda iki sütun, məzmun ən çox 1120dp

## Komponentlər
| Komponent | Fayl |
|---|---|
| `CableTimeline`: saat xətti, kabel və status düyünləri | `lib/core/widgets/cable_timeline.dart` |
| `WeekStrip`: həftəlik təqvim | `lib/core/widgets/week_strip.dart` |
| `FloatingNav`: üzən alt menyu | `lib/core/widgets/floating_nav.dart` |
| `TaskCard`: status rəngli kart | `lib/features/tasks/presentation/task_card.dart` |
| `TaskFlowPanel`: status və növbəti addım | `lib/features/tasks/presentation/task_flow_panel.dart` |
| `StatusBadge`, `CategoryIcon` | `lib/features/tasks/presentation/task_visuals.dart` |

## İkonlar
- Ümumi ikonlar: Material Icons, outlined
- İş növləri: `assets/icons/*.svg`, `agy` çəkir, Claude yoxlayır
- Ortaq grid: 24×24, xətt 2, yuvarlaq uclar, fill yoxdur, şəkil 2–22 sahəsində. Tələblər: `docs/agy/prompts/icons.md`

## Mətn
Düymə nə edəcəyini deyir ("Ofisdən çıxdım"). Cümlə qısa, bütün mətnlər `app_az.arb`-də.
