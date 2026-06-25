#  Dapur Bisnis

<p align="center">
  <img src="assets/logo/logodapurbisnis.png" alt="Dapur Bisnis Logo" width="120" height="120" style="border-radius: 24px;"/>
</p>

<p align="center">
  <strong>Solusi Asisten Pintar Berbasis AI untuk Perhitungan HPP & Strategi Harga Jual UMKM</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-%230175C2.svg?style=for-the-badge&logo=Dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Google%20Gemini-714994?style=for-the-badge&logo=googlegemini&logoColor=white" alt="Gemini AI"/>
  <img src="https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Parrot OS"/>
</p>

---

##  Deskripsi Proyek

**Dapur Bisnis** adalah aplikasi *mobile* berbasis kecerdasan buatan (AI) yang dirancang khusus untuk membantu pelaku Usaha Mikro, Kecil, dan Menengah (UMKM) serta pedagang pemula dalam mengelola manajemen keuangan produk. Aplikasi ini menyederhanakan proses penentuan Harga Pokok Penjualan (HPP), simulasi target operasional, hingga penentuan strategi harga jual yang optimal agar terhindar dari kerugian.

Repositori ini disusun sebagai bentuk luaran praktikum dan pemenuhan tugas **Ujian Tengah Semester (UTS)** Mahasiswa S1 Informatika Engineering, dengan mengimplementasikan standar rekayasa perangkat lunak modern seperti komponen modular, manajemen *state* yang efisien, serta isolasi data rahasia (*security credential*).

---

##  Antarmuka Aplikasi (Screenshots)

<p align="center">
  <img width="22%" alt="Splash Screen" src="https://github.com/user-attachments/assets/1e02976a-4026-498d-a90d-6cf0f7a3e9ff" style="margin-right: 10px;" />
  <img width="22%" alt="Kalkulator Input" src="https://github.com/user-attachments/assets/b999a053-628f-4dd6-b114-dc7fd7828712" style="margin-right: 10px;" />
  <img width="22%" alt="Analisis AI 1" src="https://github.com/user-attachments/assets/c07973e0-a946-46a8-a8d9-cc8005241c19" style="margin-right: 10px;" />
  <img width="22%" alt="Analisis AI 2" src="https://github.com/user-attachments/assets/872fd834-bf91-4eca-b87b-6dda9d8864eb" />
</p>

---

##  Fitur Utama

- **Kalkulator HPP Terintegrasi:** Sistem perhitungan modal dinamis yang mengakumulasikan parameter biaya variabel (bahan baku produksi) dan alokasi biaya tetap (operasional bulanan) secara *real-time*.
- **Automasi Resep via Gemini AI:** Integrasi *Native AI* yang memungkinkan sistem untuk secara otomatis menghasilkan rincian bahan baku, estimasi takaran, dan perkiraan harga pasar hanya dengan menginputkan nama produk.
- **Rekomendasi Harga Berjenjang:** Modul penasihat harga berbasis AI yang memberikan tiga segmentasi harga jual (**Kompetitif**, **Standar**, dan **Premium**) berdasarkan nilai dasar HPP produk.
- **Proyeksi BEP & Omzet:** Fitur kalkulasi otomatis untuk menentukan Titik Impas (*Break Even Point*) dan estimasi profitabilitas bulanan berdasarkan target penjualan pengguna.

---

##  Tumpukan Teknologi (Tech Stack)

Aplikasi ini dibangun menggunakan ekosistem teknologi terkini:
- **Framework Utama:** Flutter SDK (Vulkan/Impeller Rendering Backend Engine)
- **Bahasa Pemrograman:** Dart
- **Kecerdasan Buatan:** Google Gemini REST API (Model: `gemini-3-flash-preview`)
- **Manajemen Lingkungan:** `flutter_dotenv` V0.14.4+ (Isolasi & Pengamanan API Key rahasia)
- **Modul Utilitas:** `intl` (Pemformatan mata uang Rupiah), `http` (Protokol jaringan REST)

---

##  Arsitektur Perangkat Lunak & Struktur Kode

Proyek ini mengedepankan prinsip modularitas dan komponen independen (*clean-code components*) guna memudahkan pemeliharaan kode (*maintainability*). Modul antarmuka utama dipisahkan ke dalam *widget-widget* khusus:

```text
lib/
├── core/
│   └── ai_service.dart               # Hubungan integrasi ke Google Gemini API
├── presentation/
│   └── cost_calculator_screen/
│       ├── cost_calculator_screen.dart
│       └── widgets/
│           ├── input_data_ai_card.dart
│           ├── biaya_variabel_section.dart
│           ├── biaya_tetap_section.dart
│           ├── hasil_hpp_card.dart
│           ├── saran_ai_card.dart
│           └── proyeksi_penjualan_card.dart
├── routes/
└── theme/
