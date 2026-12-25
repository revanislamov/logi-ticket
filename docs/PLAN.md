# Yeni istiqamət: hər şirkət üçün ticket sistemi

Qeyd tarixi: 2026-12-25. Vəziyyət: ilk versiya (1.0.0) canlıdadır. Bax: `docs/SETUP.md`.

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
Suallar qısa və birlikdə verilir (istifadəçi belə istədi), hər cavab dərhal "Cavablar" bölməsinə yazılır. "Məsləhət" istifadəçinin qərarı deyil.
1. Ad: cavablanıb
2. Müştərilər: cavablanıb
3. Ödəniş: cavablanıb
4. Şirkətin öz ayarları: cavablanıb
5. İşçinin girişi: cavablanıb
6-15: cavablanıb

**Son suallar.** İstifadəçi: "mesajlaşma da olsun, digərlərini də bildiyin kimi et, sual vermədən başla". Ona görə 16-19 məsləhətlə edilib. 20: istifadəçi reponu açıq saxladı:
16. Tapşırıq kimə verilir: bir işçi, bir neçə işçi, bütün qrup? Məsləhət: üçü də
17. "Bitmədi" olanda: işçidə qalır, yoxsa rəhbərə qayıdır? Məsləhət: rəhbərə bildiriş gedir, o, yenidən təyin edir və ya vaxtını dəyişir
18. Bildirişlər və tapşırıq içində çat qalsın? Məsləhət: hə
19. iPhone sonraya qalsın? Məsləhət: hə, o vaxta qədər iPhone-da web versiya
20. GitHub reposu açıqdır, kodu hamı görür. Məsləhət: kod bağlı repoya keçsin, APK üçün ayrıca açıq repo

### Cavablar
1. **Ad: Area Ticket.** 2026-12-25-də yoxlanıb: eyni adlı proqram tapılmadı, `areaticket.app` qeydiyyatda deyil, `areaticket.com` satışdadır. Əmtəə nişanı yoxlanmayıb.
2. **Müştərilər: texniki xidmət şirkətləri** (IT, yanğın, kondisioner, lift, kamera və s.). Quruluş sonra başqa sahələrə açıq qalır (məsləhət).
3. **Ödəniş proqrama daxil deyil.** İstifadəçi şirkətlə özü razılaşır, bu mövzuya hələ girilmir: qiymət, paket, limit, sınaq müddəti yoxdur. Təklif (təsdiqlənməyib): paneldə şirkəti dayandırmaq/açmaq düyməsi.
4. **Şirkəti həm istifadəçi (admin panelindən), həm şirkətin özü qura bilir.** Eyni ayarlar iki yerdən dəyişir.
   - Qurulur: ad, loqo, iş növləri, rollar
   - Hamıda eyni: rənglər, statuslar. Filiallar sonra, tələb olsa
   - Rolun adını şirkət yazır, səlahiyyəti 4 səviyyədən seçir: Rəhbər (hər şey), Qrup başçısı (öz qrupu), İşçi (öz tapşırıqları), Satış/operator (yaradır və izləyir)
5. **Giriş: istifadəçi adı + parol.** E-poçt yoxdur. Parolu unudanda admin yenisini verir. Təklif (təsdiqlənməyib): ad bütün sistemdə təkdir, sonuna şirkət əlavə olunur (`elvin.logi`); işçinin parolunu şirkətin rəhbəri, rəhbərin parolunu istifadəçi təzələyir.
6. **Tapşırıq yaratmaq icazəsini rəhbər verir:** özü yaradır, başqa vəzifələrə də icazəni açıb-bağlayır.
7. **Tapşırıq yazı formasındadır, şəkil əlavə olunur.** İşçi bitirəndə şəkil və qeyd göndərir, tapşırığı bağlayır, ya da bitmədiyini bildirir. Təklif (təsdiqlənməyib): yalnız mətn məcburidir; müştəri, ünvan, iş növü, təcililik, son tarix istəyə bağlıdır.
8. **İnternetsiz yalnız baxmaq:** son tapşırıqlar telefonda saxlanılır. Status dəyişmək və göndərmək internet istəyir.
9. **Web-dən həm rəhbər, həm işçilər işləyə bilir.** Admin paneli ayrıdır.
10. **Firebase qalır, web Vercel-dədir.** Təklif (təsdiqlənməyib): hesab açmaq kimi server işləri Vercel funksiyalarında. Şəkillərin yeri planda seçilir. Vercel-in pulsuz planı kommersiya üçün deyil.
11. **Dillər: Azərbaycan, rus, ingilis**, üçü də ilk versiyada.
13. **"Bitdi" yetər**, rəhbərin təsdiqi lazım deyil.
14. **Müştəri bazası olur.**
15. **Aylıq hesabat olur.**
12. **Logi Group test və nümunə şirkəti olur**, gələcəkdə yeni müştərilərə göstərmək üçün. Təklif (təsdiqlənməyib): indiki 6 hesab nümunə hesab kimi qalır, məlumatlar uydurma olur.

### Əlavə qərarlar
- İki ayrı sayt, ikisi də Vercel-də: (1) tanıtım və tətbiqi yükləmə saytı, (2) admin paneli
- Tanıtım saytı hələ vacib deyil, sonraya qalır

### Claude-un seçimləri (istifadəçi "bildiyin kimi et" deyib)
- Tapşırıq bir işçiyə, bir neçə işçiyə və ya bütün qrupa verilir. "Bitmədi" olanda yaradana və rəhbərə bildiriş gedir
- Mesajlaşma: ümumi söhbət, ikili söhbət, hər tapşırığın öz söhbəti
- Şəkillər Firestore-dadır (kiçildilir, ən çox 700 KB), çünki Firebase Storage Blaze istəyir
- Server Vercel funksiyalarıdır (Frankfurt), Cloud Functions çıxarılıb
- Admin panelində şirkəti dayandırmaq düyməsi var. Filial, GPS yoxdur
- Bir tünd tema. Logo: Gemini-nin 3 eskizindən 2-cisi (bilet + xəritə nişanı), qalanları `docs/design/brand/drafts/`

## Sonra görüləcək işlər
- iPhone tətbiqi. O vaxta qədər iPhone-da web versiya
- Tanıtım və tətbiqi yükləmə saytı (Vercel, admin panelindən ayrı). O vaxta qədər tətbiq GitHub linki ilə verilir
- İşçilərin yerini göstərən GPS
- Filiallar
