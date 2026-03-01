# 🚌 Samsun Transit - Kişisel Toplu Taşıma Asistanı
## Mimari Tasarım Dokümanı

---

## 📋 Sistem Gereksinimleri Analizi

### Hedef Cihazlar
| Cihaz | İşletim Sistemi | Özellikler |
|-------|-----------------|------------|
| **Telefon** | Android 8.0+ | Tam kontrol, harita, detaylı görünüm |
| **Akıllı Saat** | Huawei Watch GT 3 SE | Wear OS, sınırlı ekran, basit UI |

### Temel Kısıtlar
- ✅ **Serverless**: Backend sunucu yok
- ✅ **Offline-first**: İnternet olmadan da çalışmalı
- ✅ **Düşük batarya tüketimi**: Özellikle saatte kritik
- ✅ **Hızlı senkronizasyon**: Telefon ↔ Saat arası hızlı veri aktarımı
- ❌ **GTFS-RT yok**: Gerçek zamanlı veri şimdilik yok

---

## 🏗️ Genel Mimari

```
┌─────────────────────────────────────────────────────────────────────┐
│                        VERİ KAYNAĞI                                  │
│              Samsun GTFS Static (JSON/Local DB)                      │
│                    ~2MB sıkıştırılmış                                │
└─────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     TELEFON (Android)                                │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  📱 ANA UYGULAMA                                               │  │
│  │  ├── Gelişmiş Harita (Google Maps/OSM)                         │  │
│  │  ├── Durak/Hat Arama & Filtreleme                              │  │
│  │  ├── Rota Planlama (Offline)                                   │  │
│  │  ├── Sık Kullanılanlar Yönetimi                                │  │
│  │  ├── Saat Konfigürasyonu                                       │  │
│  │  └── Bildirim Ayarları                                         │  │
│  └───────────────────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  💾 VERİ DEPOLAMA                                              │  │
│  │  ├── Room Database (SQLite) - 1,530 durak, 108 hat            │  │
│  │  ├── SharedPreferences - Kullanıcı ayarları                   │  │
│  │  └── WorkManager - Periyodik güncelleme (isteğe bağlı)        │  │
│  └───────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ Bluetooth / WiFi Direct
                                    │ (Data Layer API)
                                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    SAAT (Wear OS / Huawei GT 3 SE)                   │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  ⌚ SAAT UYGULAMASI                                            │  │
│  │  ├── Basit Liste Görünümü                                      │  │
│  │  ├── Yaklaşan Otobüsler (Seçili Durağa)                        │  │
│  │  ├── Favori Hatlar                                             │  │
│  │  ├── Yakındaki Duraklar                                        │  │
│  │  └── Basit Navigasyon (Varsaşan)                               │  │
│  └───────────────────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  🔔 BİLDİRİM SİSTEMİ                                           │  │
│  │  ├── Durağa Yaklaşma Bildirimi                                 │  │
│  │  ├── Otobüs Varış Bildirimi                                    │  │
│  │  └── Titreşim & Ses Uyarıları                                  │  │
│  └───────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 📦 Veri Yapısı (Serverless)

### 1. Statik GTFS Verisi (Telefonda)

```kotlin
// Room Database Entities

@Entity(tableName = "stops")
data class Stop(
    @PrimaryKey val stopId: String,           // "D_001"
    val stopCode: String?,                     // "1234"
    val stopName: String,                      // "Atakum Belediyesi"
    val stopDesc: String?,                     // "Karsısında eczane"
    val stopLat: Double,                       // 41.3xxx
    val stopLon: Double,                       // 36.2xxx
    val zoneId: String?,                       // "Zone_1"
    val stopUrl: String?,
    val locationType: Int,                     // 0=stop, 1=station
    val parentStation: String?,
    val stopTimezone: String?,                 // "Europe/Istanbul"
    val wheelchairBoarding: Int                // 0=unknown, 1=yes, 2=no
)

@Entity(tableName = "routes")
data class Route(
    @PrimaryKey val routeId: String,           // "H1"
    val agencyId: String?,                     // "SAMULAS"
    val routeShortName: String,                // "H1"
    val routeLongName: String,                 // "Havaalanı - Gar"
    val routeDesc: String?,                    // "Havalimanı servisi"
    val routeType: Int,                        // 0=tram, 3=bus, 4=ferry
    val routeUrl: String?,
    val routeColor: String?,                   // "FF0000"
    val routeTextColor: String?,               // "FFFFFF"
    val routeSortOrder: Int?
)

@Entity(tableName = "trips")
data class Trip(
    @PrimaryKey val tripId: String,
    val routeId: String,
    val serviceId: String,                     // "Hafta_ici", "Hafta_sonu"
    val tripHeadsign: String?,                 // "Gar"
    val tripShortName: String?,
    val directionId: Int?,                     // 0=outbound, 1=inbound
    val blockId: String?,
    val shapeId: String?,
    val wheelchairAccessible: Int?,
    val bikesAllowed: Int?
)

@Entity(
    tableName = "stop_times",
    primaryKeys = ["tripId", "stopSequence"]
)
data class StopTime(
    val tripId: String,
    val arrivalTime: String,                   // "08:30:00"
    val departureTime: String,                 // "08:31:00"
    val stopId: String,
    val stopSequence: Int,
    val stopHeadsign: String?,
    val pickupType: Int?,                      // 0=regular, 1=no, 2=phone
    val dropOffType: Int?,                     // 0=regular, 1=no, 2=phone
    val shapeDistTraveled: Double?
)

@Entity(tableName = "calendar")
data class Calendar(
    @PrimaryKey val serviceId: String,
    val monday: Int, val tuesday: Int, val wednesday: Int,
    val thursday: Int, val friday: Int, val saturday: Int, val sunday: Int,
    val startDate: String,                     // "20260301"
    val endDate: String                        // "20260331"
)
```

### 2. Kullanıcı Verileri

```kotlin
@Entity(tableName = "user_favorites")
data class UserFavorite(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val type: FavoriteType,                    // STOP, ROUTE, TRIP
    val targetId: String,                      // stop_id veya route_id
    val customName: String?,                   // "Evimin Durağı"
    val icon: String?,                         // "home", "work", "heart"
    val color: String?,                        // "#FF5733"
    val notifyOnArrival: Boolean = false,      // Durağa varış bildirimi
    val notifyMinutesBefore: Int = 5,          // Kaç dk önce bildir
    val createdAt: Long = System.currentTimeMillis()
)

enum class FavoriteType { STOP, ROUTE, TRIP }

@Entity(tableName = "recent_searches")
data class RecentSearch(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val query: String,                         // Arama metni
    val type: SearchType,                      // STOP_NAME, STOP_CODE, ROUTE
    val resultId: String?,                     // Bulunan ID
    val searchedAt: Long = System.currentTimeMillis()
)

// Konum bazlı hatırlatıcı
@Entity(tableName = "location_reminders")
data class LocationReminder(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val stopId: String,
    val stopName: String,
    val reminderRadiusMeters: Int = 500,       // 500m yaklaşınca bildir
    val isActive: Boolean = true,
    val createdAt: Long = System.currentTimeMillis()
)
```

### 3. Saat Senkronizasyon Verisi (Minimal)

```kotlin
// Saate gönderilecek kompakt veri (JSON formatında)
// ~50KB maksimum

data class WatchSyncData(
    val version: Int = 1,
    val syncTimestamp: Long,
    val favoriteStops: List<WatchStop>,        // Sadece favoriler
    val favoriteRoutes: List<WatchRoute>,      // Sadece favoriler
    val nearbyStopsRadiusKm: Double = 1.0,
    val settings: WatchSettings
)

data class WatchStop(
    val id: String,
    val name: String,
    val code: String?,
    val lat: Double,
    val lon: Double,
    val upcomingBuses: List<WatchBusInfo>      // Sonraki 3 sefer
)

data class WatchBusInfo(
    val routeShortName: String,
    val routeLongName: String,
    val arrivalTime: String,                   // "08:30"
    val direction: String                      // "Gar"
)

data class WatchRoute(
    val id: String,
    val shortName: String,
    val longName: String,
    val type: Int,
    val stops: List<String>                    // Sadece isimler
)

data class WatchSettings(
    val notificationEnabled: Boolean,
    val vibrationEnabled: Boolean,
    val autoSync: Boolean
)
```

---

## 🎨 Özellikler ve Kullanıcı Akışları

### Özellik 1: Durağa Gelen Araçları Görme

**Telefon Akışı:**
1. Haritadan veya listeden durak seç
2. Detay ekranı: Sonraki 5-10 sefer listesi
3. Her seferde: Hat adı, yön, varış saati
4. Yıldızla favorilere ekle

**Saat Akışı:**
1. Ana ekran: Favori duraklar listesi
2. Durağa tıkla: Sonraki 3 sefer
3. Basit görünüm: Büyük yazı, minimal bilgi

### Özellik 2: Hat Seçme ve Takip

**Telefon Akışı:**
1. Hat ara (örn: "H1" veya "havaalanı")
2. Hat detayı: Tüm duraklar, harita üzerinde çizgi
3. Favorilere ekle
4. Saat için gönder

**Saat Akışı:**
1. Favori hatlar listesi
2. Hata tıkla: Ana duraklar
3. Basit navigasyon: "Sonraki durak: XXX"

### Özellik 3: Durağa Yaklaşma Bildirimi

**Konum Bazlı Tetikleme:**
```kotlin
// Telefonda çalışan LocationService
class ProximityService : Service() {
    
    // Her 30 saniyede bir konum kontrolü (pil optimizasyonu)
    fun checkNearbyReminders(currentLocation: Location) {
        val reminders = getActiveReminders()
        
        reminders.forEach { reminder ->
            val stopLocation = getStopLocation(reminder.stopId)
            val distance = currentLocation.distanceTo(stopLocation)
            
            if (distance <= reminder.reminderRadiusMeters) {
                // Saate bildirim gönder
                sendNotificationToWatch(
                    title = "🚌 ${reminder.stopName}",
                    message = "Durağa ${distance.toInt()}m kaldı!",
                    vibrationPattern = longArrayOf(0, 300, 200, 300)
                )
                
                // Otomatik devre dışı bırak (tek seferlik)
                deactivateReminder(reminder.id)
            }
        }
    }
}
```

### Özellik 4: Saat Kontrolü (Telefondan)

**Senkronizasyon Mantığı:**
```
Telefon              Saat
  │                    │
  │── SYNC_REQUEST ───▶│
  │   (favoriler JSON) │
  │                    │
  │◀── ACK + STATUS ───│
  │                    │
  │── NOTIFICATION ───▶│ (bildirim gönder)
  │                    │
```

**Wear OS Data Layer API kullanımı:**
```kotlin
// Telefonda
class PhoneDataLayer {
    private val dataClient: DataClient = Wearable.getDataClient(context)
    private val messageClient: MessageClient = Wearable.getMessageClient(context)
    
    fun syncToWatch(data: WatchSyncData) {
        val json = Gson().toJson(data)
        val putDataReq = PutDataMapRequest.create("/transit_sync").apply {
            dataMap.putString("sync_data", json)
            dataMap.putLong("timestamp", System.currentTimeMillis())
        }.asPutDataRequest()
        
        dataClient.putDataItem(putDataReq)
    }
    
    fun sendNotificationToWatch(title: String, message: String) {
        messageClient.sendMessage(
            nodeId, 
            "/notification",
            "{\"title\":\"$title\",\"message\":\"$message\"}".toByteArray()
        )
    }
}

// Saatte
class WatchDataLayer : WearableListenerService() {
    override fun onDataChanged(dataEvents: DataEventBuffer) {
        for (event in dataEvents) {
            if (event.type == DataEvent.TYPE_CHANGED && 
                event.dataItem.uri.path == "/transit_sync") {
                
                val dataMap = DataMapItem.fromDataItem(event.dataItem).dataMap
                val json = dataMap.getString("sync_data")
                val syncData = Gson().fromJson(json, WatchSyncData::class.java)
                
                // Veriyi kaydet
                saveToWatchDatabase(syncData)
            }
        }
    }
}
```

### Özellik 5: Favoriler ve Sık Kullanılanlar

**Kategoriler:**
- 🏠 **Ev** - Günlük dönüş
- 💼 **İş** - Günlük gidiş
- 🎓 **Okul** - Eğitim
- ❤️ **Favori** - Sık kullanılan
- 🏥 **Hastane** - Sağlık
- 🛒 **Market** - Alışveriş

**Smart Sorting:**
```kotlin
fun getSmartFavorites(): List<UserFavorite> {
    val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
    val dayOfWeek = Calendar.getInstance().get(Calendar.DAY_OF_WEEK)
    
    return favorites.sortedWith(compareByDescending {
        when {
            // Sabah (6-10): İş/Okul öncelikli
            hour in 6..10 && (it.icon == "work" || it.icon == "school") -> 100
            // Akşam (16-20): Ev öncelikli
            hour in 16..20 && it.icon == "home" -> 100
            // Haftasonu: Farklı öncelik
            dayOfWeek in Calendar.SATURDAY..Calendar.SUNDAY && 
                it.icon == "heart" -> 90
            else -> 50
        }
    })
}
```

---

## 📱 Ekran Tasarımları

### Telefon Ekranları (Wireframe)

```
┌─────────────────────────────┐
│  🔍 Ara...                  │  ← Ana Ekran
├─────────────────────────────┤
│  📍 Yakındaki Duraklar      │
│  ┌─────────────────────┐    │
│  │ 🏠 Ev - 150m        │    │
│  │     Sonraki: 5 dk   │    │
│  └─────────────────────┘    │
│  ┌─────────────────────┐    │
│  │ 💼 İş - 300m        │    │
│  │     Sonraki: 12 dk  │    │
│  └─────────────────────┘    │
│                             │
│  ⭐ Sık Kullanılanlar       │
│  [Ev] [İş] [Okul] [+Tümü]   │
│                             │
│  🗺️ [HARİTAYI AÇ]          │
└─────────────────────────────┘

┌─────────────────────────────┐
│  ← Atakum Belediyesi        │  ← Durak Detay
├─────────────────────────────┤
│  📍 D_001                   │
│  41.1234, 36.5678           │
│                             │
│  ⭐ Favorilere Ekle         │
│  🔔 Bildirim Ayarla         │
│                             │
│  🚌 Gelecek Seferler:       │
│  ┌─────────────────────┐    │
│  │ H1 → Gar      5 dk  │    │
│  │ 250 → Atakum  12 dk │    │
│  │ H1 → Havalimanı 28dk│    │
│  └─────────────────────┘    │
│                             │
│  [⌚ Saate Gönder]          │
└─────────────────────────────┘

┌─────────────────────────────┐
│  ⌚ Saat Yönetimi           │  ← Saat Kontrol
├─────────────────────────────┤
│  Bağlı: Huawei GT 3 SE ✅   │
│  Son Senkronizasyon: 2 dk   │
│                             │
│  📤 Saate Gönder:           │
│  ☑️ Favori Duraklar         │
│  ☑️ Favori Hatlar           │
│  ☑️ Bildirim Ayarları       │
│                             │
│  [🔄 Şimdi Senkronize Et]   │
│                             │
│  🔔 Test Bildirimi Gönder   │
│  🗑️ Saat Verilerini Temizle │
└─────────────────────────────┘
```

### Saat Ekranları (Wireframe)

```
┌───────────┐
│ 🚌 Samsun │  ← Ana Ekran (Saat)
├───────────┤
│ 🏠 Ev     │  ← Favori Durak
│   5 dk    │
├───────────┤
│ 💼 İş     │  ← Favori Durak
│   12 dk   │
├───────────┤
│ 📍 500m   │  ← Yakındaki
│   3 durak │
├───────────┤
│ ⚙️ Ayarlar│
└───────────┘

┌───────────┐
│ ← Ev      │  ← Durak Detay (Saat)
├───────────┤
│ H1 ▶ Gar  │
│   5 dk    │
├───────────┤
│ 250▶Atakum│
│   12 dk   │
├───────────┤
│ H1▶Havalan│
│   28 dk   │
├───────────┤
│ 🔔 Bildir │
└───────────┘

┌───────────┐
│ ⚙️ Ayarlar│  ← Ayarlar (Saat)
├───────────┤
│ 🔊 Ses    │
│   [Açık]  │
├───────────┤
│ 📳 Titreş │
│   [Açık]  │
├───────────┤
│ 🔄 Oto.   │
│   [Kapalı]│
├───────────┤
│ 🔄 Manuel │
│   Senkron │
└───────────┘
```

---

## 🔧 Teknoloji Stack Önerisi

### Android (Telefon)
| Katman | Teknoloji |
|--------|-----------|
| **Dil** | Kotlin |
| **UI Framework** | Jetpack Compose |
| **Veritabanı** | Room (SQLite) |
| **Dependency Injection** | Hilt |
| **Asenkron** | Kotlin Coroutines + Flow |
| **Network** | Retrofit (GTFS güncelleme için) |
| **Konum** | Fused Location Provider |
| **Harita** | Google Maps SDK veya OSMDroid |
| **Saat İletişimi** | Wearable Data Layer API |
| **Bildirimler** | NotificationCompat |
| **Arka Plan** | WorkManager |

### Wear OS (Saat)
| Katman | Teknoloji |
|--------|-----------|
| **Dil** | Kotlin |
| **UI Framework** | Jetpack Compose for Wear |
| **Veritabanı** | Room (sadece cache) |
| **Telefon İletişimi** | WearableListenerService |
| **Sensörler** | Wearable Sensors API |

### Veri Formatı
- **Aktarım**: JSON (gzip ile sıkıştırılmış)
- **Depolama**: Protocol Buffers (opsiyonel, daha küçük)
- **Senkronizasyon**: Google Wearable Data Layer

---

## 📁 Proje Yapısı Önerisi

```
samsun-transit-app/
├── 📱 mobile/                          # Telefon uygulaması
│   ├── src/main/
│   │   ├── java/com/samsuntransit/
│   │   │   ├── data/
│   │   │   │   ├── local/              # Room DB
│   │   │   │   │   ├── dao/
│   │   │   │   │   ├── entity/
│   │   │   │   │   └── TransitDatabase.kt
│   │   │   │   ├── repository/
│   │   │   │   └── sync/               # Saat senkronizasyonu
│   │   │   ├── di/                     # Dependency Injection
│   │   │   ├── domain/
│   │   │   │   ├── model/              # Domain models
│   │   │   │   └── usecase/            # İş mantığı
│   │   │   ├── service/
│   │   │   │   ├── LocationService.kt  # Konum takibi
│   │   │   │   └── NotificationService.kt
│   │   │   ├── presentation/
│   │   │   │   ├── home/               # Ana ekran
│   │   │   │   ├── search/             # Arama
│   │   │   │   ├── stopdetail/         # Durak detay
│   │   │   │   ├── routedetail/        # Hat detay
│   │   │   │   ├── favorites/          # Favoriler
│   │   │   │   ├── watch/              # Saat yönetimi
│   │   │   │   ├── map/                # Harita
│   │   │   │   └── settings/           # Ayarlar
│   │   │   └── MainActivity.kt
│   │   └── res/                        # Resources
│   └── build.gradle.kts
│
├── ⌚ wear/                             # Saat uygulaması
│   ├── src/main/
│   │   ├── java/com/samsuntransit/
│   │   │   ├── data/
│   │   │   │   └── WatchRepository.kt
│   │   │   ├── presentation/
│   │   │   │   ├── home/               # Saat ana ekran
│   │   │   │   ├── stoplist/           # Durak listesi
│   │   │   │   ├── buslist/            # Otobüs listesi
│   │   │   │   └── settings/           # Saat ayarları
│   │   │   ├── service/
│   │   │   │   └── WearDataService.kt  # Telefon verisi dinleme
│   │   │   └── MainActivity.kt
│   │   └── res/
│   └── build.gradle.kts
│
├── 🔧 data-transformation/             # GTFS → JSON/Python
│   ├── scripts/
│   │   ├── download_gtfs.py            # GTFS indir
│   │   ├── transform_to_json.py        # JSON'a dönüştür
│   │   └── optimize_for_mobile.py      # Mobil için optimize
│   ├── output/
│   │   ├── samsun_stops.json           # ~150KB
│   │   ├── samsun_routes.json          # ~20KB
│   │   ├── samsun_trips.json           # ~500KB
│   │   └── samsun_stop_times.json      # ~2MB
│   └── requirements.txt
│
├── 📚 shared/                          # Ortak kod (opsiyonel)
│   └── src/main/java/com/samsuntransit/
│       └── model/
│           └── TransitModels.kt        # Paylaşılan modeller
│
└── 📋 docs/
    ├── api-documentation.md
    ├── database-schema.md
    └── wireframes/
```

---

## 🚀 Geliştirme Fazları

### Faz 1: Temel Telefon Uygulaması (2-3 hafta)
- [x] GTFS verisi transformasyonu
- [x] Room Database kurulumu
- [x] Temel UI (Ana ekran, Arama, Liste)
- [x] Durak detay ekranı
- [x] Favoriler sistemi
- [x] Offline çalışma

### Faz 2: Saat Uygulaması (1-2 hafta)
- [x] Wear OS proje kurulumu
- [x] Basit UI (Liste, Detay)
- [x] Telefon-saat senkronizasyonu
- [x] Veri aktarım optimizasyonu

### Faz 3: Gelişmiş Özellikler (2-3 hafta)
- [x] Konum bazlı bildirimler
- [x] Akıllı favori sıralama
- [x] Rota planlama (offline)
- [x] Performans optimizasyonu
- [x] Pil optimizasyonu

### Faz 4: İyileştirmeler (Sürekli)
- [ ] GTFS-RT entegrasyonu (ileride)
- [ ] Widget desteği
- [ ] Sesli komutlar
- [ ] Karanlık mod
- [ ] Erişilebilirlik iyileştirmeleri

---

## 📊 Veri Boyutları

| Veri | Boyut | Açıklama |
|------|-------|----------|
| `samsun_stops.json` | ~150KB | 1,530 durak |
| `samsun_routes.json` | ~20KB | 108 hat |
| `samsun_trips.json` | ~500KB | 3,773 sefer |
| `samsun_stop_times.json` | ~2MB | Tüm durak-zamanlar |
| **Toplam GTFS** | ~3MB | Sıkıştırılmamış |
| **SQLite DB** | ~2MB | Room Database |
| **Saat Sync** | ~50KB | Sadece favoriler |

---

## 💡 Önemli Tasarım Kararları

### 1. Neden Serverless?
- ✅ Maliyet sıfır
- ✅ Gizlilik (veri telefonda kalır)
- ✅ Offline çalışma
- ✅ Daha hızlı (API bekleme yok)
- ❌ Veri güncelleme manuel/indirme gerekir

### 2. Neden GTFS-RT Yok (Şimdilik)?
- ✅ Basitlik
- ✅ Pil tasarrufu (sürekli bağlantı yok)
- ✅ Offline çalışma
- ✅ Daha az karmaşıklık
- ❌ Gerçek zamanlı gecikme bilgisi yok

### 3. Neden Telefon Master, Saat Slave?
- ✅ Saat pilini korur
- ✅ Saatte karmaşık UI yok
- ✅ Telefonda tam kontrol
- ✅ Saat sadece gösterim ve basit bildirim

### 4. Senkronizasyon Stratejisi
- ✅ Sadece favoriler (veri boyutu küçük)
- ✅ Manuel + otomatik seçenek
- ✅ Bluetooth/WiFi (hızlı ve güvenilir)
- ✅ JSON formatı (okunabilir, debug kolay)

---

## 🎯 Sonuç

Bu tasarım:
1. **%100 Offline** - İnternet olmadan çalışır
2. **Serverless** - Backend maliyeti yok
3. **Çift Cihaz** - Telefon kontrol, saat takip
4. **Kişiselleştirilmiş** - Favoriler ve akıllı sıralama
5. **Pil Dostu** - Optimize konum ve senkronizasyon
6. **Genişletilebilir** - İleride GTFS-RT eklenebilir

Başlangıç için **Faz 1** (temel telefon uygulaması) önerilir. Bu sana çalışan bir prototip verir ve sonrasında saat entegrasyonu ekleyebilirsin.

Hangi fazdan başlamak istersin? 🚀