# Yuva

Yuva, Web Tasarımının Temelleri dersi final projesi için hazırlanmış hayali bir akıllı ev markasının web sitesidir. Site, Photoshop'ta hazırlanan arayüz tasarımının Türkçe ve İngilizce, her ekrana uyan canlı hâlidir.

## Kullanılan teknolojiler

- HTML, CSS (renk, yazı ve boşluk değerleri `site/css/degiskenler.css` içinde)
- JavaScript (kütüphane kullanılmadı)
- PowerShell ile yazılmış küçük bir site oluşturucu

## Klasörler

- `kaynak/parcalar`: Her sayfada ortak olan üst ve alt bölüm. Bir kez yazılır.
- `kaynak/sayfalar`: Sayfaların kendi içeriği.
- `kaynak/metin`: Türkçe ve İngilizce metinler.
- `kaynak/ikonlar`: Lucide ikonları.
- `site`: Yayınlanan site.

## Kurulum

1. Depoyu bilgisayara indir.
2. `kaynak` içinde değişiklik yaptıysan siteyi yeniden oluştur:

   ```powershell
   powershell -ExecutionPolicy Bypass -File olustur.ps1
   ```

3. `site/index.html` dosyasını tarayıcıda aç.

## Canlı adres

https://olcayokumus07.github.io

## Durum

Ana sayfa, Aydınlatma, Hakkımızda, İletişim ve 404 sayfaları Türkçe ve İngilizce hazır. Arama motoru dosyaları eklendi. Hız ve erişilebilirlik testleri yapıldı (Lighthouse: mobil performans 97-100, erişilebilirlik ve SEO 100).

## Kaynaklar

- Yazı tipleri: Poppins ve Inter (Google Fonts)
- İkonlar: Lucide
- Fotoğraflar: Annie Spratt, Vitaly Gariev, Lotus Design (Unsplash)
- Kodlama sırasında yapay zekâ aracı olarak Claude kullanıldı.
