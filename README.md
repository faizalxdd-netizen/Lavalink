# Server Lavalink untuk bot musik

Deploy folder ini sebagai **service terpisah** di Railway. Bot Bad Bunny dan Joji hanya mengirim perintah ke server ini.
Satu server Lavalink ini cukup untuk **kedua bot sekaligus**: isi `LAVALINK_HOST` dan `LAVALINK_PASSWORD` yang sama di kedua service bot.

## Pasang di Railway
1. Taruh file di folder ini (`Dockerfile`, `application.yml`, `yt-dlp-wrapper.sh`) langsung di dalam sebuah repo GitHub.
2. Railway → **New Service** → pilih repo itu.
3. **Variables** di service Lavalink: `LAVALINK_PASSWORD` = password acak yang panjang (wajib).
4. **Settings → Networking → Generate Domain** (contoh: `lavalink-xxxx.up.railway.app`).
5. **Variables** di service BOT (Bad Bunny **dan** Joji): `LAVALINK_HOST` = domain tadi tanpa `https://`, dan `LAVALINK_PASSWORD` yang sama.
6. Cek dengan `/diag` di Joji (khusus admin): `ytsearch` harus menampilkan jumlah hasil lebih dari 0, dan versi Lavalink harus **4.2 atau lebih baru** (Discord mewajibkan enkripsi suara DAVE).

## Kalau lagu ketemu tapi gagal diputar: "Sign in to confirm you're not a bot"
YouTube memblokir alamat server hosting seperti Railway. Solusinya: beri Lavalink **cookie akun YouTube**.

**Pakai akun Google BARU khusus untuk ini, jangan akun utamamu.** Ada risiko akun itu dibatasi YouTube.

Dari HP (Firefox untuk Android):
1. Pasang **Firefox** dan ekstensi **Cookie-Editor** atau **YT-DLP Cookie Exporter** (cari di menu Add-ons Firefox).
2. Buka **tab privat**, masuk ke youtube.com dengan akun khusus tadi, dan pastikan video bisa diputar.
3. Buka ekstensi, pilih **Export → Netscape**, lalu **salin** teksnya.
4. **Tutup tab privat tanpa keluar (sign out)**. Jangan buka YouTube lagi dengan sesi itu, karena YouTube bisa mengganti cookie-nya.
5. Railway → service **Lavalink** → Variables → tambah **`YT_COOKIES`** → tempel teksnya → simpan. Service otomatis deploy ulang.
6. Tes `/play`. Cookie bersifat rahasia seperti password: jangan dibagikan atau di-screenshot.

Cookie bisa kedaluwarsa setelah beberapa minggu. Kalau error yang sama muncul lagi, ulangi langkah 2-5.

Variabel lain (opsional, di service Lavalink):
- `YTDLP_CLIENTS` = mis. `default,android_vr` untuk mencoba klien YouTube lain tanpa cookie (tidak ada jaminan).
- `YTDLP_REMOTE_EJS` = `1` hanya jika muncul error soal "challenge solver".
- `YT_COOKIES_B64` = alternatif `YT_COOKIES`, isinya cookie dalam base64.

## Soal SoundCloud (cadangan, MATI secara default)
Spotify dan Apple Music **tidak bisa diputar langsung oleh bot mana pun** (audionya terkunci). Bot hanya membaca judul dan artis dari
link-nya, lalu mencari audionya di **YouTube**. Jadi sumber audio utama adalah YouTube. SoundCloud hanya cadangan opsional:
isi `CADANGAN_SOUNDCLOUD` = `true` di service **bot** (Joji/Bad Bunny) kalau mau mengaktifkannya. Bot hanya memakainya untuk versi yang
cocok (durasi mirip, bukan remix/cover orang lain).

## Catatan SoundCloud
Saat ini SoundCloud **rusak di Lavalink standar** (error "Did not detect any supported formats"). SoundCloud mengubah format
audionya dan Lavalink bawaan belum bisa membacanya, jadi cadangan SoundCloud belum bisa diandalkan. Ini masalah umum,
bukan salah konfigurasimu. Perbaikannya butuh plugin pihak ketiga; belum dipasang karena sumbernya belum diperiksa.

## Spotify / Apple Music (opsional)
Tanpa ini, link **lagu tunggal** tetap jalan (bot membaca judul dari halamannya). Untuk **playlist/album**:
- **Spotify**: buat app di developer.spotify.com/dashboard (gratis), lalu isi di service Lavalink:
  `SPOTIFY_ENABLED=true`, `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET`.
- **Apple Music**: `APPLEMUSIC_ENABLED=true` dan `APPLEMUSIC_TOKEN` (token diambil dari music.apple.com, panduan di README LavaSrc).

Redeploy service Lavalink sesekali supaya yt-dlp ikut versi terbaru.
