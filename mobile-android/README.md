# Samsun Transit - Android Uygulaması

Samsun Büyükşehir Belediyesi toplu taşıma uygulaması - Android versiyonu.

## 🚀 Özellikler

- ✅ **Durak Arama** - İsme veya numaraya göre durak arama (FTS destekli)
- ✅ **Yakındaki Duraklar** - GPS konumuna göre en yakın durakları listeleme
- ✅ **Favori Duraklar** - Sık kullanılan durakları kaydetme
- ✅ **Ayarlar** - Bildirimler, konum mesafesi, tema ayarları
- ✅ **Modern UI** - Material Design 3 + Jetpack Compose
- ✅ **Offline First** - Room veritabanı ile çevrimdışı çalışma

## 📱 Ekran Görüntüleri

Uygulama 4 ana sekmeden oluşur:

1. **Ara** - Durak arama ve son aramalar
2. **Yakınımda** - GPS ile yakındaki duraklar
3. **Favoriler** - Kaydedilmiş duraklar
4. **Ayarlar** - Uygulama ayarları

## 🛠️ Gereksinimler

- Android Studio Hedgehog (2023.1.1) veya daha yeni
- JDK 17
- Android SDK 34
- Kotlin 1.9+

## 🏃‍♂️ Çalıştırma

### Android Studio ile:

1. Projeyi Android Studio'da açın:
   ```bash
   File → Open → mobile-android/
   ```

2. Gradle senkronizasyonunu bekleyin

3. Emulator veya fiziksel cihaz seçin

4. ▶️ **Run** butonuna tıklayın (veya `Shift + F10`)

### Komut Satırı ile:

```bash
cd mobile-android

# Debug APK oluştur
./gradlew assembleDebug

# Cihaza yükle
adb install app/build/outputs/apk/debug/app-debug.apk
```

## 📁 Proje Yapısı

```
mobile-android/
├── build.gradle.kts              # Proje yapılandırması
├── src/main/
│   ├── AndroidManifest.xml       # Uygulama manifesti
│   ├── kotlin/com/samsuntransit/app/
│   │   ├── MainActivity.kt       # Ana aktivite
│   │   ├── SamsunTransitApp.kt   # Uygulama sınıfı
│   │   ├── data/
│   │   │   ├── local/            # Room veritabanı
│   │   │   │   └── entity/       # Veritabanı tabloları
│   │   │   └── model/            # Veri modelleri
│   │   ├── navigation/           # Navigasyon yapılandırması
│   │   └── ui/
│   │       ├── components/       # Yeniden kullanılabilir UI
│   │       ├── screens/          # Ekranlar
│   │       ├── theme/            # Tema ve renkler
│   │       └── viewmodel/        # ViewModel'ler
│   └── res/                      # Drawable, layout, vb.
```

## 🧪 Test

```bash
# Unit testler
./gradlew test

# Entegrasyon testleri
./gradlew connectedAndroidTest
```

## 📦 APK Oluşturma

### Release APK:
```bash
./gradlew assembleRelease
```

APK şu lokasyonda olacak:
`app/build/outputs/apk/release/app-release.apk`

### App Bundle (Play Store için):
```bash
./gradlew bundleRelease
```

## 🔌 ASIS API Entegrasyonu

Uygulama canlı otobüs verileri için Samsun ASIS API'sine bağlanır:

- **Base URL**: `https://samsunulasim.app`
- **Endpoint**: `/api/v1/`
- **Kimlik Doğrulama**: Bearer Token

## 📝 TODO

- [ ] Room DAO'ları tamamla
- [ ] ASIS API client implementasyonu
- [ ] Bildirim servisi (Foreground Service)
- [ ] Widget desteği
- [ ] Saat uygulaması entegrasyonu

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 🤝 Katkıda Bulunma

Katkılarınızı bekliyoruz! Lütfen önce bir issue açın.
