# Yeni çat üçün prompt

Aşağıdakını kopyala:

```
Area Ticket layihəsinə davam edirik (qovluq: ~/Desktop/ticket).
Əvvəl oxu: AGENTS.md, docs/PLAN.md, docs/SETUP.md, docs/design/template-ibank/README.md.

Qaldığımız yer: məhsul sualları. Ad seçilib (Area Ticket).
docs/PLAN.md-dəki sual 2-dən davam et: sualları bir-bir ver, hər birinə qısa məsləhətini yaz,
cavabımı dərhal docs/PLAN.md-ə qeyd et. Lazım bilsən, funksiyaları genişləndirən əlavə sual ver.

Suallar bitəndə dəqiq plan yaz və mənə göstər. Mən təsdiqləməmiş dizayna, logoya və koda başlama.
Təsdiqdən sonra ardıcıllıq: logo (scripts/agy.sh ilə, Gemini), dizayn, kod.

Azərbaycan dilində, qısa danış.
```

## Bilinməli olanlar
- Rənglər: fon `#0B0B0C`, mətn `#FFFFFF`, vurğu və düymə `#C8F53B` (düymə yazısı qara)
- Dizayn istinadı: `docs/design/template-ibank/`, 89 ekran, yalnız bu kompüterdə
- Canlı Firebase `logi-ticket-az-a272f`: 6 hesab, giriş, işçi siyahısı işləyir. İşçi əlavə etmək işləmir (Functions yoxdur)
- Parollar yalnız `.env.local`-dadır
- Release APK: `scripts/build-apk.sh`. Köhnə Logi versiyası: `~/Desktop/logi-ticket-0.1.0.apk` və GitHub Releases
- Repo açıqdır: plan və şablon push edilməzdən əvvəl istifadəçidən soruş

## İstifadəçinin gözləyən işləri
- Admin parolunu dəyişmək (çatda yazılıb, repo açıqdır)
- Firebase konsolu → Authentication → Settings → User actions → "Enable create"-i söndürmək
- Çatda göndərilmiş iki sudo parolunu dəyişmək
