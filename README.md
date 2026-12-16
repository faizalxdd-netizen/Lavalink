# Server Lavalink untuk bot musik

Deploy folder ini sebagai **service terpisah** di Railway. Bot Bad Bunny dan Joji hanya mengirim perintah ke server ini.
Satu server Lavalink ini cukup untuk **kedua bot sekaligus**: isi `LAVALINK_HOST` dan `LAVALINK_PASSWORD` yang sama di kedua service bot.

## Pasang di Railway
1. Taruh folder `lavalink/` ini di repo GitHub-mu (boleh repo yang sama dengan bot).
2. Railway → **New Service** → pilih repo → **Settings → Root Directory** = `lavalink`.
3. **Variables** di service Lavalink:
   - `LAVALINK_PASSWORD` = password acak yang panjang (wajib).
4. **Settings → Networking → Generate Domain** (contoh: `lavalink-xxxx.up.railway.app`).
5. **Variables** di service BOT (Bad Bunny **dan** Joji):
   - `LAVALINK_HOST` = domain tadi, tanpa `https://`
   - `LAVALINK_PASSWORD` = sama persis
   - `LAVALINK_PORT` = `443` dan `LAVALINK_SECURE` = `true` (default, boleh dikosongkan)
6. Cek log bot: harus muncul `[lavalink] node utama tersambung`. Lalu coba `?play joji glimpse of us` (Bad Bunny) atau `!play joji glimpse of us` (Joji).
7. Kalau tersambung tapi tidak ada suara, jalankan `!diag` (khusus admin, di Joji) dan lihat versi Lavalink-nya. Harus **4.2 atau lebih baru**, karena Discord mewajibkan enkripsi suara DAVE.

## Spotify / Apple Music (opsional)
Tanpa ini, link **lagu tunggal** tetap jalan (bot membaca judul dari halamannya). Untuk **playlist/album**:
- **Spotify**: buat app di developer.spotify.com/dashboard (gratis), lalu isi di service Lavalink:
  `SPOTIFY_ENABLED=true`, `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET`.
- **Apple Music**: `APPLEMUSIC_ENABLED=true` dan `APPLEMUSIC_TOKEN`. Token diambil dari music.apple.com
  (DevTools → cari token `ey...` di file `index-*.js`, panduan lengkap di README LavaSrc). Token bisa kedaluwarsa.

## Kalau YouTube diblokir
Server hosting sering diblokir YouTube. Bot otomatis memakai SoundCloud sebagai cadangan, jadi musik tetap jalan
(tapi bisa bukan versi resmi). Untuk membantu YouTube: isi `YT_COOKIES_B64` (cookies.txt dari akun YouTube
**cadangan**, jangan akun utama, lalu di-base64). Ada risiko akun tersebut dibatasi YouTube.
Redeploy service Lavalink sesekali supaya yt-dlp ikut versi terbaru.
