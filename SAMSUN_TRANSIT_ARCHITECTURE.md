# 🚌 Samsun Transit - Sunucusuz (Serverless) Mimari Tasarımı

> Bu doküman, Samsun toplu taşıma verilerini (`samsun_v25.db`) arka planda özel bir sunucu (VPS/VDS) barındırmadan, doğrudan Android ve Huawei Watch (HarmonyOS) üzerinde çalıştıracak mimariyi açıklar.

---

## 🎯 Temel Gereksinimler ve Yaklaşım

| Özellik | Açıklama |
|---------|----------|
| **Sunucusuz (Serverless)** | Python (`samsun.py`) gibi 7/24 çalışacak bir arka uç (backend) sunucusu olmayacak |
| **Ağ (API) Katmanı** | Canlı veriler (Otobüs nerede, durağa ne zaman gelecek) doğrudan mobil cihazın/saatin interneti üzerinden Samsun ASIS / YBS / Samulaş API'lerine atılacak isteklerle alınacak |
| **Veritabanı Katmanı (DB)** | Oluşturduğumuz `samsun_v25.db` (veya bunun sıkıştırılmış JSON hali) uygulamanın içine gömülecek (Local Storage) |
| **Platformlar** | Android (Akıllı Telefon) + Huawei Watch GT 3 SE (HarmonyOS/LiteOS Akıllı Saat) |

---

## 🏗️ Sistem Mimarisi

### 1. Veri ve Depolama Katmanı (Local DB)

Sunucu olmadığı için statik veriler (Hat listesi, durak koordinatları, fiyatlar) cihazın kendi hafızasında durmalıdır.

**Yöntem:** Uygulama mağazaya yüklenirken, GTFS uyumlu hazırladığımız veritabanı (veya optimize edilmiş JSON versiyonu) uygulamanın "assets/raw" klasörüne gömülecek.

**Avantajı:** Kullanıcı durak ararken, fiyatlara bakarken veya hat güzergahını çizerken **SIFIR internet harcar** ve anında açılır.

### 2. Canlı Veri Katmanı (Doğrudan API - Direct Fetch)

Kullanıcı bir durağa tıklayıp "Yaklaşan Araçlar" dediğinde, arka uca sormak yerine, telefon/saat doğrudan ASIS API'sine bağlanır.

**ASIS API (SmartStations / RealTimeData):** Ön yüz, durağın ID'sini ("30602" gibi) yerel DB'den alır, ardından doğrudan `https://api.samsun.bel.tr/...` adresine cihazın IP'si üzerinden GET isteği atarak yaklaşan araçları ve plakalarını çeker.

**YBS API:** Samair saatleri veya özel fiyatlı veriler için doğrudan YBS API uçlarına istek atılır.

### 3. Akıllı Saat ve Telefon Haberleşmesi (Huawei Watch GT 3 SE)

Huawei Watch GT 3 SE, HarmonyOS alt yapısını kullanır. Sunucusuz mimaride saatin çalışması için iki yöntem vardır:

#### A. Bağımsız Çalışma (Standalone - Tercih Edilen)

Saatin kendi Wi-Fi veya Bluetooth üzerinden aldığı internet ile direkt Samsun ASIS API'ye bağlanmasıdır. Saat uygulamasının içine sadece gerekli favori durakların ID'leri kaydedilir. Saat bu ID'leri API'ye sorup sonucu ekranda gösterir.

#### B. Companion App (Telefondan Veri Çekme)

Telefon ASIS'ten veriyi çeker ve Bluetooth üzerinden saatin ekranına (Huawei Message API ile) "Otobüs 3 dk sonra geliyor" şeklinde veri fırlatır.

---

## 📱 Özellikler ve Akış Seti (Senaryolar)

### Senaryo 1: Favori Durağımı Kontrol Etme (Saatte ve Telde)

1. Kullanıcı telefondan veya saatten "Turgut Özal Öğrenci Yurdu" durağını favoriler. (Yerel DB'de ID: 5065)
2. Sabah kalkıp saate bakar
3. Saat, 5065 ID'si ile ASIS API'sine (SmartStations veya Muadili) eşzamanlı istek atar
4. Ekranda görünür:
   ```
   [E2] - 3 dk
   [15/17] - 12 dk
   ```

### Senaryo 2: Konuma Göre Yakındaki Durakları Bulma

1. Uygulama açılır, telefon GPS'inden Enlem/Boylam alınır
2. **İnternete BAĞLANMADAN**, yerel SQLite veritabanı (veya JSON) üzerinde Haversine formülü ile kullanıcının 500m çapındaki duraklar bulunur
3. Haritada duraklar gösterilir
4. Durağa tıklanınca internet üzerinden canlı ASIS verisi akar

### Senaryo 3: Durağa Geldiğimi / Otobüsün Geldiğini Haber Verme (Bildirim)

1. Kullanıcı "Beni Uyar" tuşuna basar. (Örn: R2 otobüs bekliyor)
2. Android uygulaması arkaplanda (Worker Manager / Foreground Service) veya Node.js/FCM gerekmeden cihazın üzerinden periyodik (örneğin 30 saniyede bir) ASIS RealTimeData API'sini sorgular
3. Araç, durağın koordinatına 500 metre yaklaştığında telefon titreşir, Bluetooth üzerinden Huawei Watch'a bildirim yollar: "R2 Hattı durağa yaklaştı! Hazırlan."
4. Aynı şekilde, otobüse bindiğinde "Gideceğim durağı seç", GPS takip eder, durağa 200m kala telefon ve saat "İneceksin" diye titrer. (Tamamen çevrimdışı GPS takibiyle bile yapılabilir)

---

## 💡 Yaratıcı Özellik Fikirleri (API Tasarrufu Sağlayan)

Sunucuya yük bindirmeden, cihazın %100 yerel DB'sini ve yerleşik sensörlerini (GPS, Pedometre) kullanan akıllı asistan özellikleri:

### 1. "Akıllı Uyanma / Hazırlanma" Alarmı (Proaktif Asistan)

**Nasıl Çalışır:** Uygulamaya "Her sabah 07:45'te Turgut Özal durağından R2'ye bineceğim" dersiniz.

**DB Avantajı:** Sistem durağın koordinatını DB'den çevrimdışı bilir.

**API Tasarrufu:** Sistem sadece 07:35 ile 07:45 arasında ASIS API'sini yoklar.

**Bildirim:** "R2 durağa yaklaştı, evden çıkmak için 3 dakikan var!" diye saatinize ve telefonunuza titreşim yollar.

### 2. Çevrimdışı İnecek Durak Takibi (Offline Uyku Modu)

**Nasıl Çalışır:** Otobüse bindiğinizde "Beni Atakum Endüstri Meslek Lisesinde uyar" dersiniz ve uyursunuz.

**DB Avantajı:** İnternetiniz kapalı olsa bile, uygulama arka planda sadece cihazın GPS'ini kullanarak hedeflenen durağın (DB'den alınan) koordinatına olan mesafeyi ölçer.

**Bildirim:** Durağa 300 metre kala (internetsiz) saatiniz titrer ve sizi uyandırır: "Bir sonraki durakta iniyorsun!"

### 3. Yürüme Mesafesi ve Kalori Hesaplayıcı

**Nasıl Çalışır:** Seçtiğiniz bir durağa yürümek istediğinizde, mevcut konumunuz ile DB'deki durak koordinatı arasında Haversine formülüyle kuş uçuşu (veya Mapbox ile gerçek) mesafe hesaplanır.

**Bildirim:** Ekranda ve saatte "Durağa 400m var, ortalama 5 dakikada yürürsün (Yaklaşık 30 kalori)" şeklinde gösterir. Araç 3 dk sonra gelecekse "Koşmalısın!" diye kırmızı uyarı verir.

### 4. Telefondan Saate Otomatik Rotasyon ("Handoff")

**Nasıl Çalışır:** Telefondan bir otobüsün detayına baktığınızda uygulamayı kapatıp telefonu cebinize koyarsınız.

**Bildirim:** O anki "Takip Edilen Araç" seansı Bluetooth ile saate aktarılır (Handoff). Artık telefonu hiç çıkarmadan saat ekranında sadece kalan süreyi canlı geri sayım olarak izlersiniz.

### 5. Akıllı Saat ve Telefon Widget'ı (Tek Tıkla Takip)

**Nasıl Çalışır:** Telefonun ana ekranına veya saatin kadranına (Watch Face / Complication) bir Widget koyarsınız.

**Bildirim:** Uygulamaya girmeden, ekranda favori durağınızdaki otobüsün kaç dakika sonra geleceği (API'den periyodik çekilerek) sürekli yazar.

---

## 🛠️ Seçilecek Teknolojiler (Sunucusuz Stack)

| Bileşen | Önerilen Teknoloji | Neden |
|---------|-------------------|-------|
| **Mobil Uygulama (Android)** | Flutter (Dart) veya Kotlin (Native) | Flutter, hem çok hızlı UI tasarımı sağlar, hem harita (Mapbox/Google Maps) entegrasyonu iyidir. Telefon tarafında yerel SQLite desteği mükemmeldir. |
| **Akıllı Saat (Watch)** | HarmonyOS DevEco Studio (ArkTS / JS) | Huawei Watch serisi WearOS(Google) DEĞİLDİR, kendi diliyle yazılmalıdır. Hafif bir JS framework ile çalışır. |
| **Veritabanı (DB)** | SQLite (`.db` dosyası) veya Sıkıştırılmış `.json` | Önceden derlenmiş (Pre-populated) DB olarak uygulamanın içine konacak. OTA (Over-the-air) güncelleme ile ayda bir yenisi internetten indirilebilir (Github raw linkinden). |
| **Sunucu (Backend)** | YOK | Her şey doğrudan Client (Uygulama) -> ASIS API şeklinde donanımsal yürütülür. |

---

## 🚀 Yol Haritası (Nasıl Başlarız?)

### Adım 1: Veritabanını Mobile Uyumlu Hale Getirmek

Mevcut `samsun_v25.db` dosyasını küçültüp, sadece mobil uygulamanın okuyacağı optimize edilmiş bir hale veya SQLite Asset dosyasına dönüştürmek (Bu şu anki DB modeli ile doğrudan gömülebilir).

**Hazır Scriptler:**
- `database/analyze_db.py` - DB analizi
- `database/export_to_json.py` - JSON dönüştürme
- `database/create_mobile_db.py` - Mobil SQLite oluşturma

### Adım 2: API Doğrulaması

Mobil cihazlardan (Farklı IP'ler) CORS hatası veya WAF (Güvenlik Duvarı) takılması olmadan ASIS API'lerinin uygulamadan okunabildiğini bir Test (Postman/Flutter HTTP) ile tespit etmek.

### Adım 3: Cross-Platform Arayüz Çizimi

Flutter gibi bir yapıyla mobil uygulama arayüzlerini ve harita bileşenini eklemek.

### Adım 4: Watch App Entegrasyonu

Huawei'nin "Health Kit" veya doğrudan bağımsız "HarmonyOS App" altyapısıyla bildirimleri saata aktaran modülü yazmak.

---

## 📊 Sistem Diyagramı

```
┌─────────────────────────────────────────────────────────────────────┐
│                        📱 CİHAZ (Android)                            │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  YEREL DEPOLAMA (Offline)                                     │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐   │   │
│  │  │ stops.json  │  │ routes.json │  │ transit.db (SQLite) │   │   │
│  │  └─────────────┘  └─────────────┘  └─────────────────────┘   │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  UYGULAMA MANTIĞI                                            │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐     │   │
│  │  │ Harita   │  │ Arama    │  │ GPS      │  │ Alarm    │     │   │
│  │  │ (OSM)    │  │ (FTS)    │  │ Takibi   │  │ Yönetimi │     │   │
│  │  └──────────┘  └──────────┘  └──────────┘  └──────────┘     │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                              │                                      │
│                              ▼ (İnternet Gerekli)                   │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  CANLI VERİ (API İstekleri)                                  │   │
│  │  GET https://api.samsun.bel.tr/stop/{id}                     │   │
│  │  GET https://api.samsun.bel.tr/realtime/{route}              │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ Bluetooth/Wi-Fi
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        ⌚ HUAWEI WATCH (HarmonyOS)                   │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  BAĞIMSIZ MOD (Standalone)                                   │   │
│  │  • Wi-Fi üzerinden ASIS API'ye doğrudan bağlanma             │   │
│  │  • Favori duraklar senkronizasyonu                           │   │
│  │  • Basit saat görünümü                                       │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  COMPANION MOD (Telefon Bağlı)                               │   │
│  │  • Telefondan bildirim alma                                  │   │
│  │  • Handoff (Aktarım) desteği                                 │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## ⚡ Performans Hedefleri

| İşlem | Hedef Süre | Not |
|-------|-----------|-----|
| Uygulama Açılışı | < 2 sn | Yerel DB'den |
| Durak Arama | < 100 ms | FTS ile |
| Harita Yükleme | < 3 sn | Offline tile'lar |
| ASIS API Yanıt | < 2 sn | Canlı veri |
| Saat Senkronizasyonu | < 5 sn | Bluetooth |

---

## 📝 Notlar

- **ASIS API Rate Limit:** Mobil cihazlardan yapılan istekler için rate limit kontrol edilmeli
- **Pil Optimizasyonu:** GPS ve API polling için agresif pil yönetimi
- **Offline-First:** Temel özellikler internet olmadan çalışmalı
- **Güvenlik:** API anahtarları (varsa) cihazda güvenli saklanmalı

---

*Bu mimari tasarım, Samsun Büyükşehir Belediyesi'nin açık veri politikası çerçevesinde geliştirilmektedir.*
