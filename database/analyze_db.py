#!/usr/bin/env python3
"""
Samsun Transit DB Analyzer
Mevcut veritabanını analiz eder ve mobil optimizasyon için öneriler sunar.
"""

import sqlite3
import json
import os

DB_PATH = "samsun_v25.db"
OUTPUT_DIR = "assets"


def analyze_database():
    """Veritabanı yapısını ve boyutlarını analiz et."""
    if not os.path.exists(DB_PATH):
        print(f"❌ Hata: {DB_PATH} bulunamadı!")
        print("💡 Lütfen veritabanı dosyasını bu dizine kopyalayın.")
        return None

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    # Tablo listesini al
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table'")
    tables = cursor.fetchall()

    print("=" * 60)
    print("📊 SAMSUN TRANSIT - VERİTABANI ANALİZİ")
    print("=" * 60)

    total_size = 0
    table_stats = []

    for table in tables:
        table_name = table[0]

        # Satır sayısı
        cursor.execute(f"SELECT COUNT(*) FROM '{table_name}'")
        row_count = cursor.fetchone()[0]

        # Örnek veri boyutu (KB)
        cursor.execute(f"SELECT * FROM '{table_name}' LIMIT 1")
        sample = cursor.fetchone()
        if sample:
            # Tahmini boyut hesaplama
            cursor.execute(f"SELECT SUM(LENGTH(CAST(rowid AS BLOB))) FROM '{table_name}'")
            table_size = cursor.fetchone()[0] or 0
        else:
            table_size = 0

        table_stats.append({
            "name": table_name,
            "rows": row_count,
            "size_kb": round(table_size / 1024, 2)
        })

        total_size += table_size

        print(f"\n📁 Tablo: {table_name}")
        print(f"   Satır sayısı: {row_count:,}")
        print(f"   Tahmini boyut: {table_size / 1024:.2f} KB")

    conn.close()

    print("\n" + "=" * 60)
    print(f"📦 TOPLAM BOYUT: {total_size / 1024:.2f} KB ({total_size / (1024*1024):.2f} MB)")
    print("=" * 60)

    return table_stats


def generate_optimization_report(stats):
    """Optimizasyon raporu oluştur."""
    if not stats:
        return

    print("\n🔧 OPTİMİZASYON ÖNERİLERİ:")
    print("-" * 60)

    recommendations = []

    for table in stats:
        name = table["name"]
        rows = table["rows"]
        size = table["size_kb"]

        if rows > 1000:
            recommendations.append({
                "table": name,
                "action": "JSON formatına dönüştür",
                "reason": f"Büyük tablo ({rows:,} satır), okuma optimizasyonu gerekli"
            })

        if size > 500:  # 500KB'dan büyük
            recommendations.append({
                "table": name,
                "action": "Sıkıştırma ve indeksleme",
                "reason": f"Büyük boyut ({size:.0f} KB)"
            })

    if recommendations:
        for i, rec in enumerate(recommendations, 1):
            print(f"\n{i}. Tablo: {rec['table']}")
            print(f"   Aksiyon: {rec['action']}")
            print(f"   Sebep: {rec['reason']}")
    else:
        print("✅ Veritabanı zaten optimize görünüyor!")

    print("\n" + "-" * 60)
    print("📋 SONRAKİ ADIMLAR:")
    print("   1. python database/export_to_json.py")
    print("   2. python database/create_mobile_db.py")
    print("-" * 60)


if __name__ == "__main__":
    print("🚀 Samsun Transit DB Analyzer başlatılıyor...\n")

    stats = analyze_database()
    generate_optimization_report(stats)

    print("\n✅ Analiz tamamlandı!")
