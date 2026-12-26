# Implementation Plan — LMS Mobile (`lms_personal`)

Dokumen ini berisi mapping arsitektur dan rencana implementasi aplikasi LMS Mobile berbasis **Flutter** dengan dua role utama: **`student`** dan **`lecturer`**.

## 1. Prinsip Arsitektur

- **Feature-First Clean Architecture**: Setiap fitur dipisahkan ke dalam layer `data/`, `domain/`, dan `presentation/`.
- **Single Source of Truth untuk Tema ("One for All")**: Seluruh warna dan styling bersumber dari `lib/app/theme/`. Mengubah warna `primary` (baik dari preset maupun response API saat ada event tertentu) langsung memperbarui seluruh aplikasi tanpa hardcode warna di widget.
- **Role-Based Access di Level Router**: `GoRouter` + `role_guard.dart` menjaga agar `student` hanya bisa mengakses area `/student/*` dan `lecturer` hanya bisa mengakses area `/lecturer/*`.
- **Modular & Ringkas**: Folder `features/` hanya dibagi menjadi tiga domain utama: `auth/`, `lecturer/`, dan `student/`.

---

## 2. Tech Stack Utama

| Kebutuhan | Paket |
| --- | --- |
| State Management & DI | `flutter_riverpod` |
| Routing & Role Guard | `go_router` |
| Networking | `dio` |
| Secure Storage (Token) | `flutter_secure_storage` |
| Local Storage (Cache Tema & Preferensi) | `shared_preferences` |

---

## 3. Struktur Folder `lib/`

```text
lib/
├── main.dart                           # Entry point (bootstrap ProviderScope & app)
│
├── app/                                # Konfigurasi global aplikasi
│   ├── app.dart                        # MaterialApp.router (subscribe ke themeProvider)
│   ├── config/
│   │   ├── app_env.dart                # Env config (dev / staging / prod)
│   │   └── app_constants.dart          # Konstanta global aplikasi
│   ├── router/
│   │   ├── app_router.dart             # Konfigurasi GoRouter
│   │   ├── route_names.dart            # Konstanta path & route name
│   │   └── role_guard.dart             # Redirect guard: unauth / student / lecturer
│   └── theme/                          # Dynamic Theme "One for All" (ala CSS vars)
│       ├── app_theme_config.dart       # Model primary, secondary, eventName, fromJson
│       ├── app_theme_presets.dart      # Preset warna (default, ramadan, hut_ri, dll.)
│       ├── app_color_extension.dart    # ThemeExtension (custom tokens lintas widget)
│       ├── app_typography.dart         # Skala font & text theme terpusat
│       ├── app_spacing.dart            # Konstanta spacing, radius, elevation
│       ├── app_theme.dart              # Builder ThemeData (light & dark) dari config
│       └── theme_provider.dart         # Riverpod state (update runtime / dari API)
│
├── core/                               # Infrastruktur teknis (tanpa UI bisnis)
│   ├── network/
│   │   ├── dio_client.dart             # Singleton Dio instance
│   │   ├── auth_interceptor.dart       # Attach Bearer token & handle 401 refresh
│   │   └── api_endpoints.dart          # Semua endpoint API dalam 1 tempat
│   ├── error/
│   │   ├── failures.dart               # Domain failure classes
│   │   └── exceptions.dart             # Data layer exceptions
│   ├── storage/
│   │   ├── secure_storage.dart         # Simpan token / session (terenkripsi)
│   │   └── local_storage.dart          # Cache preferensi & tema terakhir
│   └── utils/
│       ├── logger.dart                 # Logger terpusat
│       ├── validators.dart             # Validasi form (email, password, dll.)
│       └── formatters.dart             # Format tanggal, waktu, nilai
│
├── shared/                             # Komponen & model yang dipakai lintas fitur
│   ├── models/
│   │   ├── user_role.dart              # Enum UserRole { student, lecturer }
│   │   ├── result.dart                 # Sealed class Result<T> (Success / Failure)
│   │   └── pagination.dart             # Model pagination reusable
│   ├── widgets/                        # Design system UI (selalu ikut warna primary)
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── app_card.dart
│   │   ├── app_loading.dart
│   │   ├── app_empty_state.dart
│   │   └── app_error_view.dart
│   └── extensions/
│       ├── context_extensions.dart     # context.theme, context.appColors, context.textTheme
│       └── string_extensions.dart
│
└── features/                           # Fitur bisnis (hanya 3 domain utama)
    ├── auth/                           # Login, logout, session, fetch user & role
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── lecturer/                       # Area khusus role Lecturer
    │   ├── dashboard/                  # Kelas diajar & tugas perlu dinilai
    │   ├── courses/                    # Kelola materi, modul, & tugas
    │   ├── grading/                    # Review & beri nilai submission
    │   └── attendance/                 # Kelola presensi kelas
    │
    └── student/                        # Area khusus role Student
        ├── dashboard/                  # Ringkasan jadwal, tugas mendatang, progres
        ├── courses/                    # Daftar & detail mata kuliah
        ├── assignments/                # Lihat & kumpulkan tugas
        ├── quizzes/                    # Pengerjaan kuis
        └── grades/                     # Riwayat & transkrip nilai
```

---

## 4. Rencana Implementasi Bertahap

### Phase 1 — Foundation & Dependencies
- [ ] Tambahkan `flutter_riverpod`, `go_router`, `dio`, `shared_preferences`, `flutter_secure_storage` ke `pubspec.yaml`.
- [ ] Buat struktur folder `app/`, `core/`, `shared/`, dan `features/{auth,lecturer,student}`.
- [ ] Update `lib/main.dart` dengan `ProviderScope` dan buat `lib/app/app.dart` menggunakan `MaterialApp.router`.

### Phase 2 — Dynamic Theme "One for All" (`lib/app/theme/`)
- [ ] Buat `app_theme_config.dart` (`primary`, `secondary`, `eventName`, `fromJson` / `toJson`).
- [ ] Buat `app_theme_presets.dart` (tema default + contoh preset event).
- [ ] Buat `app_color_extension.dart` (`ThemeExtension`), `app_typography.dart`, dan `app_spacing.dart`.
- [ ] Buat `app_theme.dart` (builder `ThemeData` light & dark).
- [ ] Buat `theme_provider.dart` (Riverpod) + cache tema terakhir via `local_storage.dart`.
- [ ] Buat `shared/extensions/context_extensions.dart` untuk akses ringkas (`context.theme`, `context.appColors`).

### Phase 3 — Core Infrastructure (`lib/core/` & `lib/shared/`)
- [ ] Setup `dio_client.dart`, `auth_interceptor.dart`, dan `api_endpoints.dart`.
- [ ] Setup `failures.dart`, `exceptions.dart`, `secure_storage.dart`, dan `local_storage.dart`.
- [ ] Buat `user_role.dart` (`enum UserRole { student, lecturer }`) dan `result.dart` (`Success` / `Failure`).
- [ ] Buat komponen UI dasar di `shared/widgets/` (`AppButton`, `AppTextField`, `AppCard`, `AppLoading`, `AppEmptyState`, `AppErrorView`) tanpa hardcode warna.

### Phase 4 — Auth & Role-Based Routing (`features/auth/` & `app/router/`)
- [ ] Implementasi layer `data/`, `domain/`, dan `presentation/` di `features/auth/`.
- [ ] Buat `route_names.dart`, `app_router.dart`, dan `role_guard.dart`:
  - Belum login → `/login`
  - `student` → `/student/dashboard` (blokir akses `/lecturer/*`)
  - `lecturer` → `/lecturer/dashboard` (blokir akses `/student/*`)
- [ ] Hubungkan `authProvider` dengan `GoRouter` agar login/logout otomatis mengarahkan ke halaman sesuai role.

### Phase 5 — Feature Shells (`features/student/` & `features/lecturer/`)
- [ ] Buat shell navigasi (bottom navigation bar) untuk masing-masing role.
- [ ] Buat halaman placeholder untuk:
  - **Student:** `dashboard`, `courses`, `assignments`, `quizzes`, `grades`.
  - **Lecturer:** `dashboard`, `courses`, `grading`, `attendance`.
- [ ] Pastikan seluruh halaman membaca warna dari `context.theme` / `context.appColors`.

### Phase 6 — Verifikasi & Git
- [ ] Jalankan `flutter analyze` dan pastikan 0 error.
- [ ] Jalankan `flutter test` dan perbarui widget test jika perlu.
- [ ] Commit dan push perubahan ke GitHub.

---

## 5. Aturan Emas Pengembangan

1. **Jangan hardcode warna** (`Color(0xFF...)`) di widget fitur. Selalu gunakan `context.theme.colorScheme.primary` atau `context.appColors.*`.
2. **Jangan panggil `Dio` langsung dari UI**. Ikuti alur `Presentation → Domain → Data`.
3. **Pisahkan kode per role**. Fitur khusus mahasiswa masuk `features/student/`, fitur khusus dosen masuk `features/lecturer/`, dan komponen bersama masuk `shared/`.
