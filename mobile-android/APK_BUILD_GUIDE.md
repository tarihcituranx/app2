# APK Derleme Kılavuzu

## ⚠️ Önemli Not

Bu ortamda (VS Code/Web) APK derlenemez çünkü **Android SDK** ve **Gradle** gerekli.

---

## APK Nasıl Derlenir?

### Seçenek 1: Android Studio (Önerilen)

```bash
# 1. Projeyi indir
git clone https://builder.kiloapps.io/apps/e348bf43-00be-4710-8de7-d6adb5f62bd1.git
cd samsun-transit/mobile-android

# 2. Android Studio'da aç
# File → Open → mobile-android/

# 3. Build → Build Bundle(s) / APK(s) → Build APK(s)

# 4. APK şurada oluşur:
# app/build/outputs/apk/debug/app-debug.apk
```

### Seçenek 2: Komut Satırı (Gradle ile)

```bash
# 1. Android SDK kurulu olmalı
# 2. Projeye git
cd mobile-android

# 3. Gradle wrapper oluştur (bir kere)
gradle wrapper --gradle-version 8.5

# 4. Debug APK derle
./gradlew assembleDebug

# 5. Release APK derle (imzalama gerekli)
./gradlew assembleRelease

# APK konumu: app/build/outputs/apk/debug/app-debug.apk
```

### Seçenek 3: Docker ile Derleme

```bash
# Android build docker imajı kullan
docker run --rm -v $(pwd):/project \
  -w /project \
  mingc/android-build-box \
  ./gradlew assembleDebug
```

### Seçenek 4: GitHub Actions (CI/CD)

`.github/workflows/build-apk.yml` dosyası oluşturun:

```yaml
name: Build APK
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-java@v3
        with:
          java-version: '17'
          distribution: 'temurin'
      - name: Build APK
        run: |
          cd mobile-android
          ./gradlew assembleDebug
      - name: Upload APK
        uses: actions/upload-artifact@v3
        with:
          name: app-debug
          path: mobile-android/app/build/outputs/apk/debug/app-debug.apk
```

---

## Gereksinimler

| Araç | Sürüm | İndirme |
|------|-------|---------|
| Android Studio | Hedgehog+ | [developer.android.com/studio](https://developer.android.com/studio) |
| JDK | 17+ | [adoptium.net](https://adoptium.net) |
| Android SDK | 34+ | Android Studio ile gelir |
| Gradle | 8.5+ | `gradle wrapper` ile otomatik |

---

## APK Boyutu Tahmini

| Tür | Tahmini Boyut |
|-----|---------------|
| Debug APK | ~25-35 MB |
| Release APK | ~15-20 MB |
| App Bundle (AAB) | ~12-18 MB |

---

## Alternatif: Expo/React Native

Eğer web ortamında çalışan bir mobil uygulama isterseniz, **Expo** kullanarak React Native uygulaması yapabiliriz:

```bash
# Expo ile uygulama geliştir
npx create-expo-app samsun-transit-expo

# Web'de çalıştır
npx expo start --web

# APK build al (EAS Build)
npx eas build -p android --profile preview
```

**Not:** Expo ile APK'yı bulutta derleyebilirsiniz, yerel Android SDK gerekmez.

---

## Sonuç

Bu projede APK'yı şu şekillerde alabilirsiniz:
1. ✅ Android Studio ile manuel derleme
2. ✅ GitHub Actions ile otomatik derleme
3. ✅ Gradle + Android SDK ile komut satırı
4. ❌ Bu web ortamında derleme (MÜMKÜN DEĞİL)

Hangi yöntemi kullanmak istersiniz?
