# 🐕 Dogit — Dompet Digital

<div align="center">
  <img src="assets/images/logo.png" alt="Dogit Logo" width="120" height="120"/>
  
  **Aplikasi pencatat keuangan pribadi yang modern, cepat, dan mudah digunakan.**
  
  [![Build Status](https://github.com/YOUR_GITHUB_USERNAME/dogit-dompet-digital/actions/workflows/build.yml/badge.svg)](https://github.com/YOUR_GITHUB_USERNAME/dogit-dompet-digital/actions)
  [![Flutter](https://img.shields.io/badge/Flutter-3.41.0-02569B?logo=flutter)](https://flutter.dev)
  [![Supabase](https://img.shields.io/badge/Supabase-Database-3ECF8E?logo=supabase)](https://supabase.com)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
</div>

---

## 📱 Tampilan Aplikasi

| Beranda | Transaksi | Laporan |
|---------|-----------|---------|
| Dashboard keuangan | Catat transaksi | Analisis visual |

---

## ✨ Fitur Utama

- **📊 Dashboard Lengkap** — Total saldo, tren pengeluaran mingguan, alokasi kantong
- **💳 Multi-Dompet** — Bank, E-Money (GoPay, OVO, dll), Tunai, Investasi
- **📝 Catat Transaksi** — Pemasukan, pengeluaran, transfer antar dompet dengan foto struk
- **🎯 Anggaran (Budget)** — Atur batas pengeluaran per kategori dengan notifikasi peringatan
- **📈 Laporan Keuangan** — Grafik tren, distribusi kategori, performa anggaran
- **🔒 Keamanan** — Auth dengan Supabase, data terenkripsi, hanya bisa diakses pemilik
- **🌙 Dark Mode** — Desain elegan dark theme yang nyaman di mata
- **📴 Offline-ready** — Antarmuka tetap responsif saat koneksi terbatas

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.41 (Dart 3.11) |
| State Management | Riverpod |
| Navigation | GoRouter |
| Backend/DB | Supabase (PostgreSQL) |
| Auth | Supabase Auth |
| Storage | Supabase Storage |
| Charts | FL Chart |
| Typography | Plus Jakarta Sans |
| CI/CD | GitHub Actions |

---

## 🚀 Cara Setup & Jalankan

### Prerequisites
- Flutter SDK 3.41+
- Dart 3.11+
- Akun Supabase (gratis)

### 1. Clone Repository
```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/dogit-dompet-digital.git
cd dogit-dompet-digital
```

### 2. Setup Supabase
1. Buat project di [supabase.com](https://supabase.com)
2. Pergi ke **SQL Editor** dan jalankan file `supabase/schema.sql`
3. Copy **Project URL** dan **Anon Key** dari Settings > API

### 3. Konfigurasi Credentials
Buka `lib/core/constants/app_constants.dart` dan isi:

```dart
static const String supabaseUrl = 'https://xxxx.supabase.co';
static const String supabaseAnonKey = 'eyJhbGci...';
```

> ⚠️ **Jangan commit kredensial ke GitHub!** Gunakan environment variables atau GitHub Secrets.

### 4. Install Dependencies
```bash
flutter pub get
```

### 5. Generate Code (Freezed & Riverpod)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Jalankan Aplikasi
```bash
# Android
flutter run

# iOS (butuh Mac + Xcode)
flutter run -d ios

# Specific device
flutter devices
flutter run -d <device-id>
```

---

## 📦 Build Release

### Android APK
```bash
flutter build apk --release --split-per-abi
# Output: build/app/outputs/flutter-apk/
```

### Android App Bundle (untuk Play Store)
```bash
flutter build appbundle --release
```

### iOS (butuh Mac + Apple Developer Account)
```bash
flutter build ios --release
```

---

## 🔄 Deploy dengan GitHub Actions

1. Fork/push repo ke GitHub
2. Pergi ke **Settings > Secrets and variables > Actions**
3. Tambahkan secrets:
   - `SUPABASE_URL` — URL project Supabase kamu
   - `SUPABASE_ANON_KEY` — Anon key dari Supabase
4. Push ke branch `main` → build otomatis berjalan
5. Buat tag `v1.0.0` → release otomatis dibuat dengan APK terlampir

---

## 🗄️ Struktur Database (Supabase)

```
profiles
  └── wallets (multi-wallet per user)
  └── transactions (income/expense/transfer)
  └── categories (default + custom)
  └── budgets (per category, monthly/weekly)
```

---

## 📂 Struktur Proyek

```
lib/
├── core/
│   ├── constants/      # App constants, Supabase config
│   ├── router/         # GoRouter configuration
│   ├── theme/          # Colors, text styles, theme
│   └── utils/          # Currency & date formatters
├── data/
│   ├── datasources/    # Supabase data source
│   ├── models/         # Freezed data models
│   └── repositories/   # Repository pattern
└── presentation/
    ├── providers/       # Riverpod state providers
    ├── screens/         # App screens
    │   ├── auth/       # Login, Register, Splash
    │   ├── home/       # Dashboard
    │   ├── transaction/ # Add, list, detail
    │   ├── wallet/     # Wallet management
    │   ├── report/     # Financial reports
    │   ├── budget/     # Budget management
    │   └── profile/    # User profile
    └── widgets/        # Reusable components
        └── common/     # Buttons, cards, inputs, etc.
```

---

## 🤝 Kontribusi

Pull request sangat diterima! Untuk perubahan besar, silakan buka issue terlebih dahulu.

---

## 📄 Lisensi

[MIT License](LICENSE) © 2026 Dogit
