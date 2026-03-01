# Samsun Transit - HarmonyOS Akıllı Saat Uygulaması

Samsun Büyükşehir Belediyesi toplu taşıma uygulaması - HarmonyOS (Huawei) akıllı saat versiyonu.

## 🚀 Özellikler

- ✅ **Durak Arama** - İsme veya numaraya göre durak arama
- ✅ **Yakındaki Duraklar** - GPS konumuna göre en yakın durakları listeleme
- ✅ **Favori Duraklar** - Sık kullanılan durakları kaydetme
- ✅ **Canlı Sefer Bilgisi** - Otobüslerin gerçek zamanlı varış bilgileri
- ✅ **Koyu Tema** - Akıllı saat için optimize edilmiş karanlık arayüz
- ✅ **Kolay Kullanım** - Yuvarlak ekranlar için tasarlanmış basit arayüz

## 📱 Ekranlar

1. **Ana Sayfa / Yakınımda** - GPS ile yakındaki duraklar
2. **Ara** - Durak arama
3. **Favoriler** - Kaydedilmiş duraklar
4. **Durak Detay** - Sefer saatleri ve canlı bilgiler

## 🛠️ Gereksinimler

- DevEco Studio 4.0 veya daha yeni
- HarmonyOS SDK 4.0+
- Akıllı saat emulator veya fiziksel cihaz (Huawei Watch GT serisi, Watch 3/4 vb.)

## 🏃‍♂️ Çalıştırma

### DevEco Studio ile:

1. Projeyi DevEco Studio'da açın:
   ```bash
   File → Open → watch-harmonyos/
   ```

2. Gradle senkronizasyonunu bekleyin

3. Preview veya emulator seçin

4. ▶️ **Run** butonuna tıklayın

### CLI ile:

```bash
cd watch-harmonyos

# Hvigor build
hvigor build

# HAP dosyasını yükle
hdc app install entry/build/default/outputs/default/entry-default-signed.hap
```

## 📂 Proje Yapısı

```
watch-harmonyos/
├── build-profile.json5          # Ana build yapılandırması
├── entry/
│   ├── build-profile.json5      # Entry modül yapılandırması
│   ├── hvigorfile.ts            # Hvigor build script
│   ├── oh-package.json5         # Paket tanımı
│   └── src/main/
│       ├── ets/
│       │   ├── entryability/
│       │   │   └── EntryAbility.ets    # Giriş yeteneği
│       │   ├── api/
│       │   │   └── TransitApi.ets      # API istemcisi
│       │   ├── data/
│       │   │   └── FavoritesManager.ets # Favori yöneticisi
│       │   ├── model/
│       │   │   ├── Stop.ets            # Durak modeli
│       │   │   └── BusArrival.ets      # Sefer modeli
│       │   └── pages/
│       │       ├── Index.ets           # Ana sayfa
│       │       ├── StopDetail.ets      # Durak detay
│       │       └── Favorites.ets       # Favoriler
│       ├── resources/
│       │   └── base/
│       │       ├── element/
│       │       │   ├── string.json     # Metin kaynakları
│       │       │   └── color.json      # Renk tanımları
│       │       └── profile/
│       │           └── main_pages.json # Sayfa kayıtları
│       └── module.json5         # Modül manifest
└── README.md
```

## 🎨 Tema

Uygulama koyu tema kullanır:
- **Arka Plan**: `#121212` (Koyu siyah)
- **Yüzey**: `#1E1E1E` (Koyu gri)
- **Birincil**: `#1E88E5` (Mavi)
- **Vurgu**: `#FF9800` (Turuncu)
- **Metin**: `#FFFFFF` (Beyaz)

## 🔌 API Entegrasyonu

Uygulama şu API uç noktalarını kullanır:
- `GET /api/stops/search?q={query}` - Durak arama
- `GET /api/stops/nearby?lat={lat}&lng={lng}&radius={radius}` - Yakındaki duraklar
- `GET /api/stops/{id}/arrivals` - Durak sefer bilgileri

## 💾 Veri Saklama

Favori duraklar, HarmonyOS Preferences API kullanılarak cihazda saklanır.

## 📝 Lisans

MIT
