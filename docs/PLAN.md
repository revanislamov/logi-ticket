# Yeni istiqamət: hər şirkət üçün ticket sistemi

Qeyd tarixi: 2026-12-25. Vəziyyət: istəklər toplanır, dizayna və koda başlanmayıb.

## İstifadəçinin istədikləri
1. Proqram yalnız Logi üçün yox, ümumi olacaq: istənilən şirkət işlədə bilər
2. Müştəri tətbiqi GitHub-dan yükləyir, linki istifadəçi göndərir
3. Vercel-də web panel: istifadəçi oradan şirkət üçün admin hesabı açır və müştəriyə verir
4. Müştəri həmin hesabla girib öz ticket sistemini özü qurur
5. Gələcəkdə: işçilərin yerini göstərən GPS (indi yox)
6. Dizayn yenidən qurulur, istinad: `docs/design/template-ibank/` (yalnız bu kompüterdə). Hələ bizim dizayn düşünülmür
7. Logo Gemini ilə, `agy` CLI vasitəsilə hazırlanacaq
8. Başlamazdan əvvəl suallar verilir, funksiyalar genişləndirilir, dəqiq plan çıxarılır

## Rənglər (istifadəçi seçib, 2026-12-25)
| Ad | Kod | İşi |
|---|---|---|
| Gecə qarası | `#0B0B0C` | arxa fon |
| Saf ağ | `#FFFFFF` | mətn |
| Limon yaşılı | `#C8F53B` | vurğu və düymə |

Kontrast: ağ/qara 19.7:1, limon/qara 15.5:1, limon/ağ 1.3:1. Ona görə limon düymənin mətni qara olmalıdır, ağ yox.
Bu rənglər həm Logi qırmızısını, həm iBank bənövşəyisini əvəz edir.

## Cari koda təsiri
- Bütün məlumat şirkətə bağlanmalıdır, bir şirkət o birini görməməlidir: Firestore quruluşu və qaydalar yenidən yazılır
- Logi adı, loqosu və sabit 6 rol koddan çıxır
- Hesab açmaq server tələb edir. İndiki Cloud Functions Blaze istəyir; alternativ: Vercel server funksiyaları

## Suallar
Bir-bir verilir, hər cavab dərhal "Cavablar" bölməsinə yazılır. "Məsləhət" istifadəçinin qərarı deyil.
1. Ad: cavablanıb
2. **Növbəti sual.** Müştərilər: (a) texniki xidmət şirkətləri, (b) istənilən sahə? Məsləhət: (a) ilə başla, quruluş (b)-yə açıq qalsın
3. Pullu olacaq? Aylıq ödəniş, işçi limiti, sınaq müddəti
4. Müştəri nəyi özü qurur: loqo/rəng, rollar, iş növləri, statuslar, filiallar? Məsləhət: ilk versiyada loqo, rollar, iş növləri; statuslar hamıda eyni
5. İşçinin girişi: (a) e-poçt, (b) telefon, (c) şirkət kodu + istifadəçi adı + parol? Məsləhət: (c)
6. Tapşırığı kim yaradır: rəhbər, satış, şirkətin öz müştərisi?
7. Tapşırıqda nə var: ünvan/xəritə, şəkil, imza, son tarix, təcililik, bir neçə işçi, material/qiymət?
8. İnternetsiz işləmə və bildirişlər lazımdır?
9. Web paneldə yalnız istifadəçi şirkət açır, yoxsa şirkət rəhbəri də işini oradan idarə edir?
10. Server: (a) Vercel funksiyaları (Firebase pulsuz qalır, şəkil üçün ayrıca yer lazımdır), (b) Firebase Blaze (bank kartı)? Vercel-in pulsuz planı kommersiya üçün deyil
11. Dillər (az, ru, en)? iPhone lazımdır?
12. Logi Group ilk müştəri kimi qalsın? İndiki 6 hesab saxlanılsın?

### Cavablar
1. **Ad: Area Ticket.** 2026-12-25-də yoxlanıb: eyni adlı proqram tapılmadı, `areaticket.app` qeydiyyatda deyil, `areaticket.com` satışdadır. Əmtəə nişanı yoxlanmayıb.
