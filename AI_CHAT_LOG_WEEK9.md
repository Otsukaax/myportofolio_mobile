# AI Conversation Log - Individual Assignment 9

Ringkasan transkrip percakapan antara Mahasiswa (*User*) dan AI Assistant (*Gemini 4 Hydrogen / Antigravity*) selama proses pengerjaan Tugas Individu 9: Flutter Backend Integration, Authentication, and CI/CD.

---

### Percakapan #1 - Analisis Tugas 9

**Pengguna (30 November 2026, 13:12 WIB):**

> analisis tugas 9

**AI Assistant:**

Berdasarkan panduan `tugas-9.pdf`, kondisi repositori `myportofolio_mobile` pasca-Tugas 8 dan Tutorial 10, serta backend Django `myportofolio`, berikut analisis kebutuhan Tugas 9:

1. **Target Bagian Portofolio**: Mengintegrasikan bagian **`Education`** (`/api/v1/educations/` dari Tugas 6 dan `lib/screens/education_form.dart` dari Tugas 8) ke backend DRF dengan operasi baca (*read-only*) publik dan operasi tulis (*write*) terautentikasi berbasis token.
2. **Fondasi yang Sudah Siap dari Tutorial 10**: Dependensi (`http`, `provider`, `flutter_secure_storage`, `json_annotation`, `json_serializable`, `build_runner`), pengecualian `*.g.dart` di `.gitignore` dan `analysis_options.yaml`, `AuthState`, `LoginScreen`, `ensureLoggedIn(context)`, `ApiClient`/`ApiException`, serta workflow `.github/workflows/main.yaml`.
3. **Checklist Pengerjaan**:
   - Membuat model `lib/models/education.dart` dengan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` pada `id` serta field *read-only* server, lalu men-generate `lib/models/education.g.dart`.
   - Memperluas `lib/services/api_client.dart` dengan `getEducations()` (`GET`) dan `createEducation()` (`POST` dengan header `Authorization: Token <key>`).
   - Membangun `lib/screens/education_list_screen.dart` (`FutureBuilder` dengan `initState()`, `RefreshIndicator`, penanganan `loading`/`error`+`Retry`/`empty`) dan `lib/screens/education_detail_screen.dart`, lalu menghubungkannya ke `lib/screens/menu.dart`, `lib/widgets/experience_card.dart`, dan `lib/widgets/left_drawer.dart`.
   - Melakukan refactor `lib/screens/education_form.dart` agar terautentikasi melalui `ensureLoggedIn(context)`, mengirim `POST /api/v1/educations/`, dan menangani `ApiException` (termasuk status `401`).
   - Memastikan CI GitHub Actions tetap hijau dan menambahkan badge CI serta pembaruan dokumentasi pada `README.md`.
4. **Catatan Teknis**:
   - `gpa` pada `EducationSerializer` Django adalah `DecimalField` yang secara bawaan diserialisasi DRF sebagai string atau `null`, sehingga disarankan dimodelkan sebagai `String?` di Dart dan mengirim `null` saat kosong.
   - `started_at` dan `ended_at` menggunakan format `"YYYY-MM-DD"` sesuai `DateField` Django dan implementasi `EducationFormPage` pada Tugas 8.
5. **Opsi Fitur Ekstra (Rubrik Nilai 4)**: Menambahkan unit test `MockClient` untuk `ApiClient` dan/atau dukungan `DELETE`/`PATCH` terautentikasi.

---

### Percakapan #2 - Diskusi & Review Bagian 1 (Model JSON `Education`)

**Pengguna (30 November 2026, 13:30 WIB):**

> boleh tuh idenya
> oiya, untuk catatannya gpa nya berarti dijadikan string, kalau tanggalnya ikutin yang udah diimplementasikan sebelumnya di education
> kalo gitu, bahas yang bagian pertama dulu dong

**AI Assistant:**

Memetakan seluruh field `EducationSerializer` (`id`, `institution`, `degree`, `gpa`, `started_at`, `ended_at`, `is_current`, `star_count`, `is_starred`, `starred_by_names`) ke properti Dart pada `lib/models/education.dart` beserta anotasi `@JsonKey(includeToJson: false)` dan nilai default untuk field *read-only* server, serta alur `dart run build_runner build --delete-conflicting-outputs`.

**Pengguna (30 November 2026, 13:53 WIB - 13:55 WIB):**

> ermm, coba cek punyaku
> bikinin cmd nya biar aku bisa langsugn copas

**AI Assistant:**

Memeriksa `lib/models/education.dart` dan hasil generasi `lib/models/education.g.dart` yang dibuat secara mandiri oleh pengguna:
- Seluruh field, tipe data, anotasi `@JsonSerializable(fieldRename: FieldRename.snake)`, dan `@JsonKey(includeToJson: false)` sudah sesuai.
- `lib/models/education.g.dart` otomatis diabaikan oleh `.gitignore`.
- Verifikasi `flutter analyze` (`No issues found!`) dan `dart format` (`0 changed`) lolos tanpa isu.
- Memberikan saran perintah *commit* Bagian 1 (`feat(models): add Education JSON-serializable model`) untuk dijalankan pengguna di terminal.

---

### Percakapan #3 - Review Bagian 2 (API Client, List Screen, Detail Screen, dan Navigasi)

**Pengguna (30 November 2026, 18:59 WIB - 19:32 WIB):**

> anu, coba cek
> *(Meminta konfirmasi dan commit Bagian 2)*

**AI Assistant:**

Mereview 6 berkas yang dibuat dan diperbarui pengguna secara mandiri (`lib/services/api_client.dart`, `lib/screens/education_list_screen.dart`, `lib/screens/education_detail_screen.dart`, `lib/screens/menu.dart`, `lib/widgets/experience_card.dart`, `lib/widgets/left_drawer.dart`):
- `getEducations()` dan `createEducation()` sudah sesuai dengan pola `ApiClient` dan menyertakan header `Authorization: Token <key>`.
- `EducationListScreen` menginisialisasi `Future` di `initState()`, menyediakan `RefreshIndicator`, serta menangani state `loading`, `error` (dengan tombol `Retry`), dan `empty`.
- `EducationDetailScreen` menampilkan seluruh 10 field `Education`.
- Navigasi `"Lihat Education"` pada halaman utama dan `"Educations"` pada `LeftDrawer` sudah terhubung.
- Hasil verifikasi: `dart format` (`0 changed`), `flutter analyze` (`No issues found!`), dan `flutter test` (`All tests passed!`).
- Melakukan *commit* Bagian 2 (`feat(network): add Education API client methods and list/detail screens`) pada branch `dev` setelah konfirmasi pengguna.

---

### Percakapan #4 - Review Bagian 3 (Refactor Formulir Terautentikasi `EducationFormPage`)

**Pengguna (30 November 2026, 20:23 WIB - 21:22 WIB):**

> next, cek lagi
> *(Meminta konfirmasi dan commit Bagian 3)*

**AI Assistant:**

Mereview refactor `lib/screens/education_form.dart` beserta proteksi `ensureLoggedIn(context)` pada `lib/widgets/experience_card.dart` dan `lib/widgets/left_drawer.dart`:
- Pengiriman `POST /api/v1/educations/` menggunakan token dari `AuthState`, mengonversi `gpa` kosong menjadi `null`, serta mencegah pengiriman ganda dengan state `_isSubmitting`.
- Respons sukses menampilkan `AlertDialog` konfirmasi dari data server dengan opsi *Lihat Daftar* dan *OK*.
- Penanganan `ApiException` menampilkan `SnackBar` error, dan pada status `401` otomatis memanggil `AuthState.logout()` serta mengarahkan login ulang melalui `ensureLoggedIn(context)`.
- Hasil verifikasi: `dart format` (`0 changed`), `flutter analyze` (`No issues found!`), dan `flutter test` (`All tests passed!`).
- Melakukan *commit* Bagian 3 (`feat(auth): integrate Education form with authenticated POST and 401 handling`) pada branch `dev` setelah konfirmasi pengguna.

---

### Percakapan #5 - Unit Test `MockClient` untuk `ApiClient` & Review CI

**Pengguna (30 November 2026, 21:55 WIB & 22:34 WIB):**

> mockclientnya gimana?
> ohhh bikinin pseudo codenya dong

**AI Assistant:**

Menjelaskan cara kerja `MockClient` dari `package:http/testing.dart` yang disuntikkan ke konstruktor `ApiClient(client: mockClient)`, lalu menyusun pseudocode 5 skenario uji untuk `test/api_client_test.dart`:
1. `getEducations()` sukses (HTTP 200) beserta verifikasi deserialisasi *snake_case*.
2. `createEducation()` sukses (HTTP 201) dengan header `Authorization: Token <key>` dan verifikasi field *read-only* tidak ikut dikirim.
3. `createEducation()` melempar `ApiException(401)` saat token ditolak.
4. `getEducations()` melempar `ApiException(500)` pada respons non-2xx.
5. `obtainToken()` dan `logout()` menggunakan endpoint, payload, dan header token yang sesuai.

**Pengguna (30 November 2026, 22:51 WIB - 23:02 WIB):**

> cek dah, sama cek CI nya
> *(Meminta konfirmasi dan commit unit test)*

**AI Assistant:**

Memeriksa implementasi `test/api_client_test.dart` buatan pengguna dan `.github/workflows/main.yaml`:
- Hasil verifikasi: `dart format` (`Formatted 21 files (0 changed)`), `flutter analyze` (`No issues found!`), dan `flutter test` (`+6: All tests passed!`).
- Workflow `.github/workflows/main.yaml` sudah sesuai seluruh ketentuan Tugas 9 (`very_good_workflows` + `build_apk` dengan artefak `app-release-apk`).
- Melakukan *commit* (`test(network): add MockClient unit tests for ApiClient and Education endpoints`) pada branch `dev` setelah konfirmasi pengguna.

---

### Percakapan #6 - Dokumentasi `README.md` & Log Percakapan

**Pengguna (30 November 2026, 22:53 WIB & 23:13 WIB):**

> kamu buatin ai disclosurenya sama tempat pertanyaan jawabannya
> bikinin chatlognya

**AI Assistant:**

Memperbarui `README.md` dengan badge status CI GitHub Actions di bagian atas, tautan repositori backend Django dan URL PWS, pembaruan *Setup Guide* (`build_runner` dan `--dart-define=API_BASE_URL`), kerangka 4 pertanyaan reflektif di bawah heading `### Assignment 9`, serta bagian `## AI Disclosure Week 9`. Menyusun ringkasan transkrip percakapan pada berkas `AI_CHAT_LOG_WEEK9.md`.
