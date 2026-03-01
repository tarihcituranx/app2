# 🗄️ Samsun Transit - Database Tools

Bu dizin, Samsun transit veritabanını mobil uygulamalar için optimize eden araçları içerir.

## 📁 Dosyalar

| Dosya | Açıklama |
|-------|----------|
| `analyze_db.py` | Veritabanı analiz aracı |
| `export_to_json.py` | JSON formatına dönüştürücü |
| `create_mobile_db.py` | Android Room DB oluşturucu |
| `assets/` | Çıktı dizini (otomatik oluşturulur) |

## 🚀 Kullanım

### 1. Hazırlık

` samsun_v25.db` dosyasını bu dizine kopyalayın:

```bash
cd database
cp /path/to/samsun_v25.db .
```

### 2. Analiz

Veritabanı yapısını analiz edin:

```bash
python analyze_db.py
```

**Çıktı:**
- Tablo boyutları
- Satır sayıları
- Optimizasyon önerileri

### 3. JSON Export (Önerilen)

Mobil uygulama için JSON dosyaları oluşturun:

```bash
python export_to_json.py
```

**Oluşturulan dosyalar:**
- `assets/stops.json` - ~400KB - 1,530 durak
- `assets/routes.json` - ~150KB - 108 hat
- `assets/timetable.json` - ~800KB - Sefer saatleri
- `assets/metadata.json` - Uygulama bilgisi
- `*.gz` dosyaları - Sıkıştırılmış versiyonlar

### 4. SQLite Export (Alternatif)

Android Room Database kullanmak için:

```bash
python create_mobile_db.py
```

**Oluşturulan dosya:**
- `assets/transit.db` - ~800KB - Optimize edilmiş SQLite

## 📱 Android Entegrasyonu

### JSON Kullanımı (Önerilen)

```kotlin
// build.gradle (app)
android {
    sourceSets {
        main {
            assets.srcDirs = ['src/main/assets']
        }
    }
}

// Verileri yükle
val stopsJson = context.assets.open("stops.json").bufferedReader().use { it.readText() }
val stops = Gson().fromJson(stopsJson, Array<Stop>::class.java)
```

### SQLite Kullanımı

```kotlin
// Room Entity
@Entity(tableName = "stops")
data class Stop(
    @PrimaryKey val id: String,
    val name: String,
    val lat: Double,
    val lng: Double,
    val routeIds: String
)

// Pre-populated database
Room.databaseBuilder(context, AppDatabase::class.java, "transit.db")
    .createFromAsset("transit.db")
    .build()
```

## 📊 Boyut Karşılaştırması

| Format | Boyut | Kullanım Alanı |
|--------|-------|----------------|
| Orijinal DB | ~5 MB | Backend |
| `stops.json` | ~400 KB | Mobil (okuma) |
| `stops.json.gz` | ~150 KB | İndirme/Transfer |
| `transit.db` | ~800 KB | Android Room |

## ⚡ Performans

| İşlem | Süre (Tahmini) |
|-------|----------------|
| JSON Parse | < 200ms |
| SQLite Sorgu | < 50ms |
| FTS Arama | < 100ms |
| Harita Render | < 300ms |

## 🔧 Geliştirme

Yeni bir export formatı eklemek için:

1. `export_to_xxx.py` dosyası oluştur
2. `SOURCE_DB` ve `OUTPUT_DIR` sabitlerini kullan
3. `main()` fonksiyonu ile çalıştırılabilir yap

## 📝 Notlar

- **Read-Only:** Mobil veritabanları sadece okuma amaçlıdır
- **Güncelleme:** Yeni veri için scriptleri tekrar çalıştırın
- **Git:** `assets/` dizini `.gitignore`'a eklenmeli (büyük dosyalar)

## 🆘 Sorun Giderme

### "samsun_v25.db bulunamadı"
```bash
# Veritabanı dosyasının konumunu kontrol edin
ls -la samsun_v25.db

# Yoksa kopyalayın
cp /path/to/your/samsun_v25.db database/
```

### "ModuleNotFoundError"
```bash
# Gerekli kütüphaneler (built-in)
# Python 3.7+ gerekli
python --version
```

### Bellek Hatası
```bash
# Büyük veritabanları için swap artırın
# veya batch processing kullanın
```

## 📚 Kaynaklar

- [GTFS Reference](https://gtfs.org/reference/static)
- [Android Room](https://developer.android.com/training/data-storage/room)
- [SQLite FTS](https://sqlite.org/fts3.html)
