# 🚌 Samsun Transit - Serverless Mobil & Akıllı Saat Uygulaması
## Geliştirme Yol Haritası (Roadmap)

> **Mevcut arka uç (`samsun.py`) yapısını koruyarak**, tamamen istemci taraflı çalışacak yeni proje planı.

---

## 📁 Proje Yapısı

```
samsun-transit/
├── backend/                    # Mevcut - Dokunulmuyor
│   └── samsun.py              # ✅ ASIS API proxy
│
├── database/                   # 🆕 Faz 1
│   ├── samsun_v25.db          # Mevcut kaynak
│   ├── optimize_for_mobile.py # DB küçültme scripti
│   ├── export_to_json.py      # JSON dönüştürücü
│   └── assets/                # Mobil için çıktılar
│       ├── stops.json         # ~500KB
│       ├── routes.json        # ~200KB
│       └── timetable.json     # ~800KB
│
├── mobile-android/            # 🆕 Faz 2 (Kotlin)
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── java/com/samsun/transit/
│   │   │   │   ├── data/          # Room DB, Repository
│   │   │   │   ├── ui/            # Activities, Fragments
│   │   │   │   ├── map/           # Offline harita
│   │   │   │   ├── api/           # ASIS istemci
│   │   │   │   └── notification/  # Alarm yöneticisi
│   │   │   └── assets/            # JSON veritabanı
│   │   └── build.gradle
│   └── README.md
│
├── watch-harmonyos/           # 🆕 Faz 3 (ArkTS)
│   ├── entry/src/main/
│   │   ├── ets/
│   │   │   ├── pages/           # Sayfalar
│   │   │   ├── api/             # ASIS istemci
│   │   │   └── model/           # Veri modelleri
│   │   └── resources/
│   └── build-profile.json5
│
└── docs/                      # Dokümantasyon
    ├── api-integration.md
    └── testing-guide.md
```

---

## 🎯 Faz 1: Mobil Veritabanı Optimizasyonu

### Hedefler
- [ ] Mevcut `samsun_v25.db` dosyasını mobil için optimize et
- [ ] Read-only veritabanı formatı oluştur
- [ ] Toplam boyut < 2MB (sıkıştırılmış)

### Görevler

#### 1.1 DB Analiz Scripti
```python
# database/analyze_db.py
# - Tablo boyutlarını analiz et
# - Gereksiz kolonları tespit et
# - İndeksleme stratejisi belirle
```

#### 1.2 JSON Export Scripti
```python
# database/export_to_json.py
# Çıktılar:
# - stops.min.json: [id, name, lat, lng, route_ids]
# - routes.min.json: [id, name, color, stop_count]
# - timetable.min.json: [route_id, stop_id, times[]]
```

#### 1.3 Mobil SQLite Oluşturucu
```python
# database/create_mobile_db.py
# - Room DB uyumlu SQLite
# - Sadece gerekli tablolar
# - FTS (Full Text Search) indeksleri
```

### Çıktılar
| Dosya | Boyut | İçerik |
|-------|-------|--------|
| `stops.json` | ~400KB | 1,530 durak |
| `routes.json` | ~150KB | 108 hat |
| `timetable.json` | ~1.2MB | Sefer saatleri |
| `transit.db` | ~800KB | SQLite (opsiyonel) |

**Toplam: ~1.5MB** ✅

---

## 📱 Faz 2: Android Uygulaması (Kotlin)

### Teknoloji Stack
- **Dil:** Kotlin
- **UI:** Jetpack Compose
- **Database:** Room (SQLite)
- **Harita:** OSMDroid (OpenStreetMap - offline)
- **Network:** Retrofit + OkHttp
- **Konum:** FusedLocationProvider
- **Bildirim:** WorkManager + AlarmManager

### Modüller

#### 2.1 Veri Katmanı (Data Layer)
```kotlin
// Entity'ler
@Entity
data class Stop(
    @PrimaryKey val id: String,
    val name: String,
    val lat: Double,
    val lng: Double,
    val routeIds: List<String>
)

@Entity
data class Route(
    @PrimaryKey val id: String,
    val name: String,
    val color: String,
    val stops: List<String>
)
```

#### 2.2 Harita Modülü
```kotlin
// Offline OSM harita
// - MBTiles formatında offline tile'lar
// - Durak marker'ları
// - GPS konum takibi
// - Rota çizimi
```

#### 2.3 Arama Modülü
```kotlin
// FTS (Full Text Search)
// - Durak adı arama
// - Hat numarası arama
// - Konuma göre yakın duraklar
```

#### 2.4 ASIS API İstemcisi
```kotlin
// Cihazın kendi IP'sinden ASIS'e istek
class AsisApiClient {
    // NOT: samsun.py değil, doğrudan ASIS API
    suspend fun getRealtimeData(stopId: String): Result<StopData>
}
```

#### 2.5 Bildirim Sistemi
```kotlin
// GPS tabanlı alarm
class ProximityAlarmManager {
    fun setAlarmForStop(stopId: String, radiusMeters: Int = 500)
    // 500m yaklaşınca titreşim + bildirim
}
```

### Ekranlar
1. **Harita Ekranı** - Tüm duraklar, GPS konumu
2. **Arama Ekranı** - Durak/hat arama
3. **Detay Ekranı** - Durak bilgisi, ASIS canlı verisi
4. **Favoriler Ekranı** - Kayıtlı duraklar
5. **Ayarlar Ekranı** - Bildirim tercihleri, saat senkronizasyonu

---

## ⌚ Faz 3: Huawei Watch (HarmonyOS)

### Teknoloji Stack
- **IDE:** DevEco Studio
- **Dil:** ArkTS (TypeScript tabanlı)
- **API:** HarmonyOS Wearable SDK
- **Haberleşme:** Huawei Message API

### Özellikler

#### 3.1 Basit UI
```arkts
// entry/src/main/ets/pages/Index.ets
@Entry
@Component
struct FavoriteStopsPage {
  @State stops: Stop[] = []
  
  build() {
    List() {
      ForEach(this.stops, (stop) => {
        ListItem() {
          StopCard(stop: stop)
        }
      })
    }
  }
}
```

#### 3.2 Direkt ASIS Bağlantısı
```arkts
// Wi-Fi/Bluetooth üzerinden doğrudan ASIS API
function fetchStopData(stopId: string): Promise<StopData> {
  return http.request(
    'https://asis.samsun.bel.tr/api/stop/' + stopId
  )
}
```

#### 3.3 Telefon Haberleşmesi
```arkts
// Huawei Message API
// - Favori durakları telefondan al
// - Bildirimleri telefona gönder
```

### Ekranlar
1. **Favori Duraklar** - Liste görünümü
2. **Durak Detayı** - Basit saat bilgisi
3. **Ayarlar** - Telefon eşleştirme

---

## 🧪 Faz 4: Test ve Dağıtım

### 4.1 Android Testleri
```bash
# Performans testleri
- DB sorgu hızı: < 100ms
- Harita yükleme: < 3sn
- ASIS API yanıt: < 2sn

# Cihaz testleri
- Android 8.0+ (API 26+)
- 2GB RAM minimum
- Offline mod testi
```

### 4.2 Saat Testleri
```bash
# Huawei Watch GT 3 SE
- HarmonyOS 2.0+
- Wi-Fi bağlantı testi
- Batarya tüketimi: < 5%/saat
```

### 4.3 Dağıtım
```bash
# Android
- APK imzalama
- Google Play Console / APK indirme

# Huawei Watch
- AppGallery Connect
- HMS Core entegrasyonu
```

---

## 🔌 ASIS API Entegrasyonu

### Endpoint'ler (Doğrudan ASIS)
```
# Canlı durak verisi
GET https://asis.samsun.bel.tr/api/stop/{stop_id}

# Hat bilgisi
GET https://asis.samsun.bel.tr/api/route/{route_id}

# Yakındaki duraklar
GET https://asis.samsun.bel.tr/api/nearby?lat={lat}&lng={lng}&radius={m}
```

### Not
> `samsun.py` backend'i sadece geliştirme/test için kullanılacak. 
> Üretimde uygulamalar doğrudan ASIS API'ye bağlanacak.

---

## 📅 Tahmini Zaman Çizelgesi

| Faz | Süre | Bağımlılıklar |
|-----|------|---------------|
| Faz 1 | 1-2 gün | Mevcut DB erişimi |
| Faz 2 | 2-3 hafta | Faz 1 tamamlanması |
| Faz 3 | 1-2 hafta | Faz 2 API modülü |
| Faz 4 | 3-5 gün | Tüm fazlar |

**Toplam: 4-6 hafta**

---

## ⚠️ Riskler ve Çözümler

| Risk | Olasılık | Çözüm |
|------|----------|-------|
| ASIS API değişikliği | Orta | API wrapper modülü |
| Saat batarya tüketimi | Yüksek | Aggressive caching |
| Offline harita boyutu | Orta | Vektör harita (MapLibre) |
| Huawei HMS kısıtlamaları | Düşük | Fallback mekanizmaları |

---

## 🚀 Sıradaki Adımlar

1. **Bugün:** `samsun.py` ve `samsun_v25.db` dosyalarını projeye ekle
2. **Yarın:** Faz 1 - DB optimizasyon scriptlerini yaz
3. **Bu hafta:** Faz 2 - Android projesi başlat

Başlamaya hazır mısınız? 🎉
