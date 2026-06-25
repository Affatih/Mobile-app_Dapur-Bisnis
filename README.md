#  Dapur Bisnis

Dapur Bisnis adalah aplikasi *mobile* berbasis kecerdasan buatan (AI) yang dirancang untuk membantu pelaku Usaha Mikro, Kecil, dan Menengah (UMKM) dalam melakukan perhitungan Harga Pokok Penjualan (HPP), simulasi target operasional bulanan, dan strategi penentuan harga jual. 

Repositori ini disusun sebagai bentuk luaran praktikum dan pemenuhan tugas Ujian Tengah Semester (UTS), dengan mengimplementasikan konsep rekayasa perangkat lunak seperti *Clean Architecture*, manajemen *state*, dan integrasi *Application Programming Interface* (API) eksternal.

---

<img width="244" height="864" alt="image" src="https://github.com/user-attachments/assets/1e02976a-4026-498d-a90d-6cf0f7a3e9ff" />
<img width="513" height="864" alt="image" src="https://github.com/user-attachments/assets/b999a053-628f-4dd6-b114-dc7fd7828712" />
<img width="379" height="864" alt="image" src="https://github.com/user-attachments/assets/c07973e0-a946-46a8-a8d9-cc8005241c19" />
<img width="379" height="864" alt="image" src="https://github.com/user-attachments/assets/872fd834-bf91-4eca-b87b-6dda9d8864eb" />





##  Fitur Utama

- **Kalkulator HPP Terintegrasi:** Sistem perhitungan modal dinamis yang mengakumulasikan parameter biaya variabel (bahan baku produksi) dan alokasi biaya tetap (operasional bulanan).
- **Automasi Resep via Gemini AI:** Integrasi *Native AI* yang memungkinkan sistem untuk secara otomatis menghasilkan rincian bahan baku, estimasi takaran, dan perkiraan harga pasar hanya dengan menginputkan nama produk.
- **Rekomendasi Harga Berjenjang:** Modul penasihat harga berbasis AI yang memberikan tiga segmentasi harga jual (Kompetitif, Standar, Premium) berdasarkan perhitungan nilai dasar HPP.
- **Proyeksi BEP & Omzet:** Fitur kalkulasi otomatis untuk menentukan Titik Impas (*Break Even Point*) dan estimasi profitabilitas bulanan.

---

##  Tumpukan Teknologi (Tech Stack)

Aplikasi ini dikembangkan menggunakan lingkungan kerja dan dependensi berikut:
- **Framework Utama:** Flutter SDK
- **Bahasa Pemrograman:** Dart
- **Kecerdasan Buatan:** Google Gemini REST API (Model: `gemini-3-flash-preview`)
- **Manajemen Lingkungan:** `flutter_dotenv` (Pengamanan API Key)
- **Modul Utilitas:** `intl` (Pemformatan nilai mata uang), `http` (Protokol jaringan REST)

---

##  Arsitektur Perangkat Lunak

Pengembangan aplikasi ini mengedepankan prinsip modularitas guna memudahkan pemeliharaan kode (*maintainability*). Komponen antarmuka pengguna pada modul kalkulator telah dipisahkan menjadi beberapa *widget* independen, antara lain:
1. `input_data_ai_card.dart`
2. `biaya_variabel_section.dart`
3. `biaya_tetap_section.dart`
4. `hasil_hpp_card.dart`
5. `saran_ai_card.dart`
6. `proyeksi_penjualan_card.dart`

---

##  Petunjuk Instalasi & Menjalankan Aplikasi

Mengingat repositori ini menggunakan variabel lingkungan (*environment variables*) untuk menjaga kerahasiaan kunci akses, ikuti langkah berikut untuk menjalankan aplikasi di lingkungan lokal:

1. **Kloning Repositori**
   ```bash
   git clone [https://github.com/Affatih/Mobile-app_Dapur-Bisnis.git](https://github.com/Affatih/Mobile-app_Dapur-Bisnis.git)
   cd Mobile-app_Dapur-Bisnis
