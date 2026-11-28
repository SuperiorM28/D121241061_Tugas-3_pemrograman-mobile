# Air Quality App (Aplikasi Pemantau Kualitas Udara Real-Time)

Aplikasi mobile & multi-platform berbasis **Flutter** untuk memantau **Indeks Kualitas Udara (US EPA AQI)**, konsentrasi polutan, cuaca pendukung, serta prakiraan 24 jam secara *real-time* di berbagai kota di Indonesia maupun seluruh dunia.

Dibuat untuk memenuhi tugas:
**Mata Kuliah: Pemrograman Mobile — Tugas 3 (`D121241061`)**

---

## 📋 Pemenuhan Kriteria Penilaian Tugas

| Kriteria | Implementasi di Aplikasi | Lokasi File |
| :--- | :--- | :--- |
| **1. REST API** | Mengambil data kualitas udara, koordinat kota (*geocoding*), prakiraan AQI 24 jam, serta kondisi cuaca dari **Open-Meteo REST API** secara paralel, disertai dukungan opsional **WAQI REST API** (`aqicn.org`). | [`lib/services/api_service.dart`](lib/services/api_service.dart) |
| **2. Asynchronous UI** | Menggunakan **`FutureBuilder<AirQuality>`** untuk menangani 3 state UI secara eksplisit: **Loading** (`ConnectionState.waiting`), **Error** (`snapshot.hasError` + tombol *Coba Lagi*), dan **Success** (`snapshot.hasData`). | [`lib/screens/home_screen.dart`](lib/screens/home_screen.dart), [`lib/widgets/loading_state.dart`](lib/widgets/loading_state.dart), [`lib/widgets/error_state.dart`](lib/widgets/error_state.dart) |
| **3. Local Storage** | Menggunakan **`shared_preferences`** untuk menyimpan kota & koordinat terakhir, daftar **Kota Favorit**, **Riwayat Pencarian** (maks. 8 kota unik), preferensi **Dark Mode**, serta **WAQI API Token**. | [`lib/services/storage_service.dart`](lib/services/storage_service.dart), [`lib/theme/theme_controller.dart`](lib/theme/theme_controller.dart) |

---

## ✨ Fitur Utama

1. **Pencarian Kota Dinamis + Autocomplete Berbendera**: Menampilkan saran kota *real-time* (dengan *debounce* 280 ms, *highlight* kata kunci, provinsi, dan bendera negara) dari seluruh dunia.
2. **Kartu Indeks AQI + Spektrum Visual (US EPA)**:
   - 🟢 **0 – 50**: Baik (*Good*)
   - 🟡 **51 – 100**: Sedang (*Moderate*)
   - 🟠 **101 – 150**: Tidak Sehat bagi Sensitif (*Unhealthy for Sensitive Groups*)
   - 🔴 **151 – 200**: Tidak Sehat (*Unhealthy*)
   - 🟣 **201 – 300**: Sangat Tidak Sehat (*Very Unhealthy*)
   - 🟤 **300+**: Berbahaya (*Hazardous*)
3. **Prakiraan AQI 24 Jam**: Menampilkan grafik batang tren AQI per 3 jam ke depan beserta rekomendasi jam dengan udara paling bersih.
4. **Informasi Cuaca Pendukung**: Menampilkan suhu (`°C`), kelembapan (`%`), dan kecepatan angin pada lokasi terpilih.
5. **Grid Polutan Interaktif**: Menampilkan konsentrasi `PM₂.₅`, `PM₁₀`, `O₃`, `NO₂`, `SO₂`, dan `CO` lengkap dengan indikator ambang aman serta *bottom sheet* edukasi sumber & dampak polutan saat kartu diketuk.
6. **Kota Favorit & Riwayat Pencarian**: Akses cepat lewat *chips* kota favorit di bawah kolom pencarian dan riwayat pencarian bergaya modern (hapus per item atau hapus semua).
7. **Saran Kesehatan & Panduan Skala AQI**: Rekomendasi masker, ventilasi, dan olahraga luar ruangan sesuai level AQI saat ini, dilengkapi modal referensi standar US EPA.
8. **Mode Terang & Gelap (Light / Dark Mode) + Responsif**: Tampilan otomatis menyesuaikan layar HP Android/iOS, Web Browser, maupun Desktop Windows.

---

## 📁 Struktur Direktori Proyek

```text
lib/
├── main.dart                           # Entry point aplikasi & konfigurasi MaterialApp
├── models/
│   ├── air_quality.dart                # Model AQI, prakiraan jam, polutan dominan, & warna EPA
│   └── city_suggestion.dart            # Model saran kota, koordinat, & kode bendera negara
├── services/
│   ├── api_service.dart                # Integrasi REST API (Open-Meteo & WAQI) + penanganan error
│   └── storage_service.dart            # Persistensi lokal menggunakan SharedPreferences
├── theme/
│   ├── app_theme.dart                  # Skema warna & konfigurasi Light / Dark Theme
│   └── theme_controller.dart           # State controller pergantian mode tema
├── screens/
│   └── home_screen.dart                # Layar utama dengan FutureBuilder, favorit, & pencarian
└── widgets/
    ├── aqi_card.dart                   # Kartu utama skor AQI, spektrum skala, & strip cuaca
    ├── hourly_forecast_card.dart       # Grafik tren prakiraan AQI 24 jam ke depan
    ├── health_advice_card.dart         # Rekomendasi kesehatan & modal panduan skala US EPA
    ├── pollutant_grid.dart             # Grid parameter polutan interaktif + detail penjelasan
    ├── city_suggestion_list.dart       # Dropdown hasil autocomplete pencarian kota
    ├── search_history_dropdown.dart    # Dropdown riwayat pencarian terakhir
    ├── loading_state.dart              # Tampilan saat status Loading beserta skeleton
    └── error_state.dart                # Tampilan saat status Error, Retry, & kota populer
```

---

## 🚀 Cara Menjalankan Aplikasi

1. **Pasang seluruh dependencies**:
   ```powershell
   flutter pub get
   ```

2. **Jalankan pada perangkat / emulator / browser / desktop**:
   ```powershell
   flutter run                # Otomatis memilih device/emulator yang aktif
   flutter run -d chrome      # Jalankan di browser Google Chrome
   flutter run -d windows     # Jalankan sebagai aplikasi desktop Windows
   ```

3. **Jalankan analisis kode & pengujian otomatis**:
   ```powershell
   flutter analyze
   flutter test
   ```
