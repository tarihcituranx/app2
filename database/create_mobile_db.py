#!/usr/bin/env python3
"""
Samsun Transit - Mobile SQLite Creator
Android Room Database uyumlu, optimize edilmiş SQLite veritabanı oluşturur.
"""

import sqlite3
import os
import shutil
from pathlib import Path

SOURCE_DB = "samsun_v25.db"
OUTPUT_DIR = "database/assets"
MOBILE_DB_PATH = os.path.join(OUTPUT_DIR, "transit.db")


def create_optimized_database():
    """Optimize edilmiş mobil veritabanı oluştur."""
    print("=" * 60)
    print("📱 MOBİL VERİTABANI OLUŞTURUCU")
    print("=" * 60)

    if not os.path.exists(SOURCE_DB):
        print(f"\n❌ Hata: {SOURCE_DB} bulunamadı!")
        return False

    Path(OUTPUT_DIR).mkdir(parents=True, exist_ok=True)

    # Eski dosyayı sil
    if os.path.exists(MOBILE_DB_PATH):
        os.remove(MOBILE_DB_PATH)
        print("🗑️  Eski veritabanı silindi")

    # Yeni veritabanı oluştur
    conn = sqlite3.connect(MOBILE_DB_PATH)
    cursor = conn.cursor()

    print("\n🏗️  Tablolar oluşturuluyor...")

    # Stops tablosu - FTS (Full Text Search) destekli
    cursor.execute("""
        CREATE TABLE stops (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            route_ids TEXT
        )
    """)

    # FTS sanal tablo (arama için)
    cursor.execute("""
        CREATE VIRTUAL TABLE stops_fts USING fts4(
            name,
            content='stops',
            content_rowid='rowid'
        )
    """)

    # Routes tablosu
    cursor.execute("""
        CREATE TABLE routes (
            id TEXT PRIMARY KEY,
            short_name TEXT NOT NULL,
            long_name TEXT,
            color TEXT DEFAULT '007AFF',
            stop_ids TEXT
        )
    """)

    # Timetable tablosu - optimize edilmiş
    cursor.execute("""
        CREATE TABLE timetable (
            route_id TEXT,
            stop_id TEXT,
            arrival_time TEXT,
            PRIMARY KEY (route_id, stop_id, arrival_time)
        )
    """)

    # İndeksler
    cursor.execute("CREATE INDEX idx_stops_location ON stops(lat, lng)")
    cursor.execute("CREATE INDEX idx_timetable_route ON timetable(route_id)")
    cursor.execute("CREATE INDEX idx_timetable_stop ON timetable(stop_id)")

    print("   ✅ Tablolar oluşturuldu")

    # Verileri aktar
    print("\n📥 Veriler aktarılıyor...")
    transfer_data(cursor)

    # FTS indeksini doldur
    print("\n🔍 Arama indeksi oluşturuluyor...")
    cursor.execute("""
        INSERT INTO stops_fts(rowid, name)
        SELECT rowid, name FROM stops
    """)

    # Optimize et
    print("\n⚡ Veritabanı optimize ediliyor...")
    cursor.execute("VACUUM")
    cursor.execute("ANALYZE")

    conn.commit()
    conn.close()

    # Boyut kontrolü
    size = os.path.getsize(MOBILE_DB_PATH)
    original_size = os.path.getsize(SOURCE_DB)

    print("\n" + "=" * 60)
    print("✅ MOBİL VERİTABANI HAZIR!")
    print("=" * 60)
    print(f"\n📦 Orijinal boyut: {original_size / (1024*1024):.2f} MB")
    print(f"📱 Mobil boyut: {size / 1024:.2f} KB")
    print(f"💾 Sıkıştırma: %{(1 - size/original_size)*100:.1f}")
    print(f"\n📁 Konum: {MOBILE_DB_PATH}")

    return True


def transfer_data(cursor):
    """Kaynak veritabanından verileri aktar."""
    source_conn = sqlite3.connect(SOURCE_DB)
    source_cursor = source_conn.cursor()

    # Durakları aktar
    print("   🚏 Duraklar aktarılıyor...")
    source_cursor.execute("""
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

    stops_data = []
    for row in source_cursor.fetchall():
        stops_data.append((
            row[0],  # id
            row[1],  # name
            round(row[2], 6),  # lat
            round(row[3], 6),  # lng
            row[4] or ""  # route_ids
        ))

    cursor.executemany(
        "INSERT INTO stops VALUES (?, ?, ?, ?, ?)",
        stops_data
    )
    print(f"      {len(stops_data):,} durak eklendi")

    # Hatları aktar
    print("   🚌 Hatlar aktarılıyor...")
    source_cursor.execute("""
        SELECT 
            r.route_id,
            r.route_short_name,
            r.route_long_name,
            r.route_color,
            GROUP_CONCAT(DISTINCT s.stop_id) as stop_ids
        FROM routes r
        LEFT JOIN trips t ON r.route_id = t.route_id
        LEFT JOIN stop_times st ON t.trip_id = st.trip_id
        LEFT JOIN stops s ON st.stop_id = s.stop_id
        GROUP BY r.route_id
    """)

    routes_data = []
    for row in source_cursor.fetchall():
        routes_data.append((
            row[0],  # id
            row[1],  # short_name
            row[2] or "",  # long_name
            row[3] or "007AFF",  # color
            row[4] or ""  # stop_ids
        ))

    cursor.executemany(
        "INSERT INTO routes VALUES (?, ?, ?, ?, ?)",
        routes_data
    )
    print(f"      {len(routes_data):,} hat eklendi")

    # Sefer saatlerini aktar (sadece ilk 5 sefer)
    print("   ⏰ Sefer saatleri aktarılıyor...")
    source_cursor.execute("""
        SELECT 
            t.route_id,
            st.stop_id,
            st.arrival_time
        FROM stop_times st
        JOIN trips t ON st.trip_id = t.trip_id
        ORDER BY t.route_id, st.stop_id, st.arrival_time
    """)

    # Her route-stop kombinasyonu için sadece ilk 5 sefer
    timetable_dict = {}
    for row in source_cursor.fetchall():
        key = (row[0], row[1])  # route_id, stop_id
        if key not in timetable_dict:
            timetable_dict[key] = []
        if len(timetable_dict[key]) < 5:  # Sadece ilk 5
            timetable_dict[key].append(row[2][:5])  # HH:MM format

    timetable_data = []
    for (route_id, stop_id), times in timetable_dict.items():
        for time in times:
            timetable_data.append((route_id, stop_id, time))

    cursor.executemany(
        "INSERT INTO timetable VALUES (?, ?, ?)",
        timetable_data
    )
    print(f"      {len(timetable_data):,} sefer kaydı eklendi")

    source_conn.close()


if __name__ == "__main__":
    create_optimized_database()
