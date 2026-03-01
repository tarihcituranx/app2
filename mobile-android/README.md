# Samsun Transit - Android Uygulaması

Samsun şehir içi otobüs uygulaması. Serverless mimari ile çalışan, offline-first yaklaşımlı native Android uygulaması.

## Özellikler

- 🔍 **Durak Arama** - Hızlı durak arama (FTS - Full Text Search)
- 📍 **Yakındaki Duraklar** - GPS ile yakındaki durakları bulma
- ⭐ **Favoriler** - Sık kullanılan durakları kaydetme
- 🔔 **Bildirimler** - Otobüs yaklaştığında bildirim alma
- 🗺️ **Offline Destek** - İnternet olmadan durak bilgilerine erişim
- 🎨 **Modern UI** - Material Design 3 ile modern arayüz

## Teknoloji Stack

| Teknoloji | Açıklama |
|-----------|----------|
| **Kotlin** | Programlama dili |
| **Jetpack Compose** | UI toolkit |
| **Room** | Local database |
| **Retrofit** | HTTP client (ASIS API) |
| **Coroutines** | Asenkron işlemler |
| **DataStore** | Preferences storage |

## Proje Yapısı

```
mobile-android/
├── src/main/kotlin/com/samsuntransit/app/
│   ├── data/
│   │   ├── local/           # Room entities, DAOs, Database
│   │   ├── model/           # Data models
│   │   └── remote/          # API client, models
│   ├── ui/
│   │   ├── components/      # Reusable UI components
│   │   ├── screens/         # Screen composables
│   │   ├── theme/           # Colors, Typography, Theme
│   │   └── viewmodel/       # ViewModels
│   ├── navigation/          # Navigation setup
│   └── MainActivity.kt      # Main activity
└── build.gradle.kts         # Build configuration
```

## Kurulum

1. **Gereksinimler:**
   - Android Studio Hedgehog (2023.1.1) veya üstü
   - JDK 17+
   - Android SDK 34

2. **Projeyi Açın:**
   ```bash
   cd mobile-android
   ```

3. **Derleyin:**
   ```bash
   ./gradlew build
   ```

4. **Çalıştırın:**
   - Android Studio'da `Run` (▶) butonuna basın
   - Veya: `./gradlew installDebug`

## ASIS API Entegrasyonu

