# Web / PWA yayın akışı (staging + canlı)

Canlı site: **https://cilginkafalar.io**  
Test sitesi: **https://staging.cilginkafalar.io** (Hostinger’da bir kez oluşturulur)

Bu repoda Hostinger’a otomatik yükleme yok. Her yayın: derle → `dist/` paketini yükle.

## Neden iki ortam?

| Ortam | Amaç |
|---|---|
| **staging** | Yeni özellikleri canlıyı bozmadan dene; turuncu `STAGING` şeridi görünür |
| **production** | Aileye / dışarıya açık canlı site |

Kod buraya (Git) gitti diye canlı **değişmez**. Yalnızca production paketini `public_html`’e yükleyince canlı güncellenir.

## 1) Hostinger’da staging subdomain (bir kerelik)

1. hPanel → **Domains** / **Subdomains**
2. Subdomain: `staging` → tam ad: `staging.cilginkafalar.io`
3. Document root’u canlıdan **ayrı** tut:
   - Canlı: `cilginkafalar.io/public_html` (veya mevcut kök)
   - Staging: örn. `cilginkafalar.io/public_html_staging` veya `domains/staging.cilginkafalar.io/public_html`
4. SSL’i aç (Let’s Encrypt). PWA / “Ana ekrana ekle” HTTPS ister.
5. DNS yayılınca `https://staging.cilginkafalar.io` boş veya “coming soon” dönebilir; ilk yüklemeden sonra oyun gelir.

> Subdomain paneldeki etiketler Hostinger planına göre değişebilir; önemli olan **ayrı klasör + HTTPS**.

## 2) Derleme

Makinede Flutter kurulu olmalı.

```bash
cd apps/mobile

# Test sitesi (önerilen varsayılan yol)
./tool/build_web.sh staging

# Canlı (bilerek)
./tool/build_web.sh production
```

Çıktı (repo kökünde):

```text
dist/web-staging/                         # veya web-production/
dist/cilginkafalar-staging-<git>-<hash>.zip
```

Script `main.dart.js` dosyasını içerik hash’li yeni ada çevirir; tarayıcı eski JS’i tutmaz.

## 3) Yükleme

### Staging

1. `dist/web-staging/` içeriğini staging document root’a yükle  
   (veya zip’i açıp aynı yere koy)
2. Eski `main.dart.*.js` dosyalarını temizleyebilirsin; `index.html` yeni ada işaret eder.
3. Kontrol: `https://staging.cilginkafalar.io` → turuncu **STAGING** şeridi + sürüm etiketi

### Production (canlı)

1. Staging’de maçı bitirdiğinden emin ol
2. `./tool/build_web.sh production`
3. `dist/web-production/` → canlı `public_html`
4. Kontrol: `https://cilginkafalar.io` → **STAGING şeridi olmamalı**

File Manager, FTP veya `scp` kullanılabilir. Örnek (kendi kullanıcı/host ile):

```bash
# örnek — gerçek host/kullanıcı senin Hostinger bilgilerin
scp -r dist/web-staging/* kullanici@host:~/domains/staging.cilginkafalar.io/public_html/
```

## 4) Hızlı kontrol listesi

- [ ] Staging’de turuncu şerit var
- [ ] Canlıda turuncu şerit yok
- [ ] Ana menüde sürüm satırı yeni git kısa özetini gösteriyor
- [ ] Oda kur / katıl / bir maç akışı (botlarla) çalışıyor
- [ ] Telefonda Chrome/Safari’de açılıyor; gerekirse hard refresh

## 5) Sonraki adım (multiplayer)

Gerçek oda sunucusu gelince staging ve production için ayrı `wss://` adresleri kullanın (ör. `wss://game-staging…` / `wss://game…`). İstemci `ORTAM` dart-define’ına göre URL seçebilir; bu doküman yalnızca statik web paketini kapsar.
