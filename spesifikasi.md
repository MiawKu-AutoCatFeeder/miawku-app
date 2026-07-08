## DESAIN UI / ANTARMUKA (FLUTTER)

Aplikasi ini memiliki gaya desain "Clean, Minimalist, & Modern".
Warna Dominan: Putih, Sage Green (Hijau Lembut), dan Aksen Oranye.
Font: Google Fonts (Poppins atau Montserrat).

Berikut adalah daftar halaman (Screen) yang harus dibuat:

1. **Login Screen:**
   - Tampilan bersih dengan Logo "MiawKu" di tengah.
   - Tombol besar "Continue with Google" di bawah.
   - Tidak ada form email/password manual (hanya Google Sign-In).

2. **Onboarding Screen (Form Data Awal):**
   - Muncul jika user baru pertama kali login.
   - Form Input: Nama User, Nama Kucing, Jenis Kelamin (Radio Button: Jantan/Betina), Umur Kucing, Berat Awal.
   - Tombol "Simpan & Lanjut".

3. **Dashboard Screen (Home):**
   - **Header:** Sapaan "Welcome, [Nama User]" dan Foto Profil kecil.
   - **Jam Besar:** Widget jam digital besar di kiri atas.
   - **Kartu Stok Pakan:** Card warna hijau menampilkan Persentase Sisa Pakan (ambil data realtime).
   - **Kartu Berat Badan:** Card menampilkan Berat Terakhir Kucing & Status (Normal/Overweight).
   - **List Jadwal:** Menampilkan jadwal makan terdekat (Next Feeding).
   - **Tombol Aksi:** Tombol "Beri Makan Sekarang" (Floating atau Card khusus).
   - **Bottom Navigation Bar:** 3 Menu (Home, Jadwal, Profil).

4. **Schedule Screen (Atur Jadwal):**
   - List View menampilkan semua jadwal makan (Pagi, Siang, Sore, Malam).
   - Setiap item jadwal ada tombol toggle (On/Off) dan tombol Edit.
   - Tombol "Tambah Jadwal" (Floating Action Button).
   - Time Picker untuk memilih jam makan.

5. **Profile Screen:**
   - Menampilkan Info Akun User (Nama, Email, Tombol Logout).
   - Menampilkan Info Kucing (Card khusus berisi Nama Kucing, Ras, Umur).
   - Tombol "Edit Profil" untuk mengubah data kucing.