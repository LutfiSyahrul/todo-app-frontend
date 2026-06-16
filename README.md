# Todo List App Frontend

Sistem ini adalah aplikasi mobile Android/iOS untuk Todo List yang dibangun menggunakan **Flutter** (Dart), menggunakan **Provider** sebagai state management, dan berkomunikasi dengan backend Express.js menggunakan **Dio HTTP Client**.

---

## 🛠️ Teknologi & Arsitektur Utama
- **Flutter (Material 3)**: Framework UI modern untuk tampilan yang premium, mulus, dan responsif.
- **Provider**: Pengelola status (*state management*) untuk sinkronisasi state data pengguna, tugas, dan filter UI secara terpusat.
- **Dio**: HTTP Client canggih untuk melakukan request API dengan fitur Interceptor.
- **SharedPreferences**: Penyimpanan lokal di perangkat untuk menyimpan token autentikasi (JWT) agar pengguna tidak perlu login berulang kali.

---

## 📂 Struktur Direktori Proyek (`lib/`)

```
lib/
│
├── config/           # Konfigurasi aplikasi (konstanta API, dsb)
├── models/           # Definisi model data (User, Task) untuk serialisasi JSON
├── providers/        # State management (Auth, Task, UI State)
├── screens/          # Halaman UI (Login, Register, Home, Add, Detail, Profile)
├── services/         # Layanan koneksi API (HTTP request menggunakan Dio)
├── widgets/          # Widget kustom reusable (TaskCard, FilterButtons)
└── main.dart         # Entry point aplikasi & inisialisasi provider global
```

---

## 🔄 Alur Flow Sistem (Frontend)

Berikut adalah diagram alur navigasi dan interaksi data pada aplikasi mobile:

```mermaid
graph TD
    Start[Buka Aplikasi] --> CheckToken{Ada Token di Local?}
    CheckToken -->|Ya| Home[Home Screen - Daftar Tugas]
    CheckToken -->|Tidak| Login[Login Screen]
    
    Login -->|Belum punya akun| Register[Register Screen]
    Register -->|Sukses Regis| Login
    Login -->|Sukses Login| SaveToken[Simpan Token ke SharedPreferences]
    SaveToken --> Home
    
    Home -->|Klik Tambah/Edit| AddScreen[Add/Edit Task Screen]
    Home -->|Klik Detail| DetailScreen[Task Detail Screen]
    Home -->|Klik Profil| ProfileScreen[Profile Screen]
    Home -->|Klik Toggle Status| TaskToggle[Ubah Status Tugas & Update UI]
    
    ProfileScreen -->|Logout| ClearToken[Hapus Token & Kembali ke Login]
```

### 1. Alur Autentikasi & Penyimpanan Token
- Saat user berhasil login atau register, token JWT yang dikirim oleh backend akan disimpan secara lokal menggunakan **SharedPreferences** dengan kunci `auth_token`.
- **Dio Interceptor**: Setiap kali aplikasi mengirim request ke backend (misalnya mengambil daftar tugas), Interceptor Dio secara otomatis mengambil `auth_token` dari SharedPreferences dan menempelkannya pada header HTTP `Authorization: Bearer <token>` secara global.

### 2. Alur Manajemen Tugas & State Management
- `TaskProvider` mengelola array tugas utama (`_tasks`). 
- Saat `HomeScreen` terbuka, method `fetchTasks()` dipanggil untuk meminta daftar tugas terbaru dari backend API.
- **Penyaringan Lokal (Responsive Filter)**: Untuk kecepatan optimal, pencarian teks, pemfilteran status (`pending`/`completed`), dan filter prioritas (`low`/`medium`/`high`) dilakukan secara lokal di sisi klien menggunakan variabel filter dari `UiProvider`. Hal ini menghindari request server yang bertubi-tubi (spam) dan memberikan efek instan pada UI.
- Saat user menambahkan (`addTask`), mengubah (`updateTask`), mengubah status (`toggleTask`), atau menghapus tugas (`deleteTask`), provider akan memicu request API yang sesuai ke backend, memutakhirkan memori lokal `_tasks`, dan memanggil `notifyListeners()` untuk memperbarui antarmuka pengguna secara real-time.

---

## 🌐 Konfigurasi Alamat API (Penting)

Alamat host backend dikonfigurasi di dalam berkas [lib/config/app_constants.dart](file:///d:/a-todotask/todo-app-frontend/lib/config/app_constants.dart):

```dart
class AppConstants {
  // Untuk testing di device/emulator Android:
  static const String apiBaseUrl = 'http://10.0.2.2:3000/api';
  // Untuk running di desktop/web local:
  // static const String apiBaseUrl = 'http://localhost:3000/api';
}
```

> [!IMPORTANT]
> **Kenapa menggunakan `10.0.2.2`?**
> Emulator Android berjalan dalam jaringan virtualnya sendiri. Jika diatur ke `localhost`, emulator akan mencoba mengakses dirinya sendiri, bukan PC Anda. Alamat `10.0.2.2` adalah jembatan khusus (loopback IP) yang disediakan Android SDK untuk merujuk ke `localhost` komputer host Anda.
> 
> *Jika dijalankan pada **iOS Simulator** di macOS, Anda dapat menggunakan `http://localhost:3000/api` karena simulator iOS berbagi jaringan langsung dengan sistem Mac.*

---

## 🚀 Cara Menjalankan Frontend
1. Pastikan Flutter SDK sudah terinstal di komputer Anda (`flutter --version`).
2. Masuk ke folder frontend: `cd todo-app-frontend`.
3. Jalankan perintah untuk mengunduh semua library dependensi proyek:
   ```bash
   flutter pub get
   ```
4. Hubungkan perangkat emulator Android/iOS Anda atau colokkan HP fisik yang sudah diaktifkan *Developer Options (USB Debugging)*.
5. Jalankan aplikasi menggunakan IDE (VS Code / Android Studio) atau lewat terminal:
   ```bash
   flutter run
   ```
