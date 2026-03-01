#!/usr/bin/env python3
"""
Samsun Transit DB to JSON Exporter
Veritabanını mobil uygulama için optimize edilmiş JSON dosyalarına dönüştürür.
"""

import sqlite3
import json
import os
import gzip
from pathlib import Path

DB_PATH = "samsun_v25.db"
OUTPUT_DIR = "database/assets"


def ensure_output_dir():
    """Çıktı dizinini oluştur."""
    Path(OUTPUT_DIR).mkdir(parents=True, exist_ok=True)
    print(f"📁 Çıktı dizini: {OUTPUT_DIR}")


def export_stops(conn):
    """Durakları JSON olarak dışa aktar."""
    print("\n🚏 Duraklar dışa aktarılıyor...")

    cursor = conn.cursor()
    cursor.execute("""
        SELECT 
            s.stop_id,
            s.stop_name,
            s.stop_lat,
            s.stop_lon,
            GROUP_CONCAT(DISTINCT r.route_id) as route_ids
        FROM stops s
        LEFT JOIN stop_times st ON s.stop_id = st.stop_id
        LEFT JOIN trips t ON st.trip_id = t.trip_id
        LEFT JOIN routes r ON t.route_id = r.route_id
        GROUP BY s.stop_id
    """)

    stops = []
    for row in cursor.fetchall():
        stops.append({
            "id": row[0],
            "name": row[1],
            "lat": round(row[2], 6),
            "lng": round(row[3], 6),
            "routes": row[4].split(",") if row[4] else []
        })

    # Minimal JSON (boşluk olmadan)
    output_path = os.path.join(OUTPUT_DIR, "stops.json")
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(stops, f, separators=(',', ':'), ensure_ascii=False)

    size = os.path.getsize(output_path)
    print(f"   ✅ {len(stops):,} durak kaydedildi")
    print(f"   📦 Boyut: {size / 1024:.2f} KB")

    return stops


def export_routes(conn):
    """Hatları JSON olarak dışa aktar."""
    print("\n🚌 Hatlar dışa aktarılıyor...")

    cursor = conn.cursor()
    cursor.execute("""
        SELECT 
            r.route_id,
            r.route_short_name,
            r.route_long_name,
            r.route_color,
            COUNT(DISTINCT t.trip_id) as trip_count
        FROM routes r
        LEFT JOIN trips t ON r.route_id = t.route_id
        GROUP BY r.route_id
    """)

    routes = []
    for row in cursor.fetchall():
        routes.append({
            "id": row[0],
            "shortName": row[1],
            "longName": row[2],
            "color": row[3] or "007AFF",
            "tripCount": row[4]
        })

    output_path = os.path.join(OUTPUT_DIR, "routes.json")
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(routes, f, separators=(',', ':'), ensure_ascii=False)

    size = os.path.getsize(output_path)
    print(f"   ✅ {len(routes):,} hat kaydedildi")
    print(f"   📦 Boyut: {size / 1024:.2f} KB")

    return routes


def export_timetable(conn):
    """Sefer saatlerini optimize edilmiş formatta dışa aktar."""
    print("\n⏰ Sefer saatleri dışa aktarılıyor...")

    cursor = conn.cursor()

    # Her durak-hat kombinasyonu için saatleri grupla
    cursor.execute("""
        SELECT 
            t.route_id,
            st.stop_id,
            st.arrival_time
        FROM stop_times st
        JOIN trips t ON st.trip_id = t.trip_id
        ORDER BY t.route_id, st.stop_id, st.arrival_time
    """)

    # Veriyi organize et: route_id -> stop_id -> [saatler]
    timetable = {}
    for row in cursor.fetchall():
        route_id = row[0]
        stop_id = row[1]
        time = row[2][:5]  # HH:MM format

        if route_id not in timetable:
            timetable[route_id] = {}
        if stop_id not in timetable[route_id]:
            timetable[route_id][stop_id] = []

        timetable[route_id][stop_id].append(time)

    # Sadece ilk 3 seferi sakla (mobil için yeterli)
    optimized_timetable = {}
    for route_id, stops in timetable.items():
        optimized_timetable[route_id] = {}
        for stop_id, times in stops.items():
            # Her durak için ilk 3 sefer
            optimized_timetable[route_id][stop_id] = times[:3]

    output_path = os.path.join(OUTPUT_DIR, "timetable.json")
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(optimized_timetable, f, separators=(',', ':'))

    size = os.path.getsize(output_path)
    route_count = len(optimized_timetable)
    print(f"   ✅ {route_count} hat için sefer saatleri kaydedildi")
    print(f"   📦 Boyut: {size / 1024:.2f} KB")

    return optimized_timetable


def create_metadata(stops, routes):
    """Metadata dosyası oluştur."""
    print("\n📋 Metadata oluşturuluyor...")

    metadata = {
        "version": "1.0.0",
        "generatedAt": "2024-01-01T00:00:00Z",
        "stats": {
            "totalStops": len(stops),
            "totalRoutes": len(routes),
            "coverage": "Samsun Merkez"
        },
        "files": {
            "stops": "stops.json",
            "routes": "routes.json",
            "timetable": "timetable.json"
        }
    }

    output_path = os.path.join(OUTPUT_DIR, "metadata.json")
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(metadata, f, indent=2, ensure_ascii=False)

    print("   ✅ metadata.json oluşturuldu")


def create_gzip_versions():
    """JSON dosyalarını gzip ile sıkıştır."""
    print("\n🗜️  Sıkıştırma yapılıyor...")

    files = ["stops.json", "routes.json", "timetable.json"]
    total_original = 0
    total_compressed = 0

    for filename in files:
        input_path = os.path.join(OUTPUT_DIR, filename)
        if os.path.exists(input_path):
            output_path = input_path + ".gz"

            with open(input_path, 'rb') as f_in:
                with gzip.open(output_path, 'wb') as f_out:
                    f_out.write(f_in.read())

            original_size = os.path.getsize(input_path)
            compressed_size = os.path.getsize(output_path)

            total_original += original_size
            total_compressed += compressed_size

            ratio = (1 - compressed_size / original_size) * 100
            print(f"   ✅ {filename}: {original_size/1024:.1f}KB -> {compressed_size/1024:.1f}KB (%{ratio:.1f} sıkıştırma)")

    print(f"\n   📦 TOPLAM: {total_original/1024:.1f}KB -> {total_compressed/1024:.1f}KB")
    print(f"   💾 Kazanç: %{(1 - total_compressed/total_original)*100:.1f}")


def main():
    """Ana fonksiyon."""
    print("=" * 60)
    print("🚀 SAMSUN TRANSIT - JSON EXPORTER")
    print("=" * 60)

    if not os.path.exists(DB_PATH):
        print(f"\n❌ Hata: {DB_PATH} bulunamadı!")
        print("💡 Lütfen veritabanı dosyasını database/ dizinine kopyalayın.")
        return

    ensure_output_dir()

    conn = sqlite3.connect(DB_PATH)

    try:
        stops = export_stops(conn)
        routes = export_routes(conn)
        timetable = export_timetable(conn)
        create_metadata(stops, routes)
        create_gzip_versions()

        print("\n" + "=" * 60)
        print("✅ Dışa aktarma tamamlandı!")
        print("=" * 60)
        print(f"\n📁 Çıktı dizini: {OUTPUT_DIR}")
        print("📱 Bu dosyaları Android projenin assets/ dizinine kopyalayın.")

    except Exception as e:
        print(f"\n❌ Hata oluştu: {e}")
        import traceback
        traceback.print_exc()

    finally:
        conn.close()


if __name__ == "__main__":
    main()
