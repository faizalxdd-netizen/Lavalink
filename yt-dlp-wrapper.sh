#!/bin/sh
# Pembungkus yt-dlp untuk Lavalink.
# - Kalau sukses: hanya hasil (JSON di stdout) yang diteruskan. Peringatan di stderr dibuang,
#   karena LavaSrc membaca keluarannya sebagai JSON dan gagal kalau ada teks lain.
# - Kalau gagal: pesan error ditampilkan supaya penyebabnya kelihatan (di log dan di bot).
# - YT_COOKIES (opsional): isi cookies.txt (format Netscape) ditempel apa adanya. Toleran terhadap
#   tab yang berubah jadi spasi dan baris yang menyatu, jadi aman ditempel dari HP.
# - YT_COOKIES_B64 (opsional): isi cookies.txt dalam base64 (alternatif).
#   Cookie membantu kalau YouTube menolak IP server ("Sign in to confirm you're not a bot").
# - YTDLP_CLIENTS (opsional): daftar klien YouTube untuk dicoba, mis. "default,android_vr".
# - YTDLP_REMOTE_EJS=1 (opsional): izinkan yt-dlp mengunduh komponen EJS dari GitHub
#   (hanya perlu kalau muncul error soal "challenge solver").
REAL=/usr/local/bin/yt-dlp-real
COOKIES=/tmp/yt-cookies.txt
TMPC=""

# Susun ulang cookie jadi format yang benar: 7 kolom dipisah TAB per baris.
# Cara kerja: baca semua kata, lalu kenali tiap cookie dari polanya
# (domain, TRUE/FALSE, path yang diawali "/", TRUE/FALSE, kedaluwarsa, nama, nilai).
normalisasi_cookie() {
  awk '
    { for (i = 1; i <= NF; i++) t[++n] = $i }
    END {
      print "# Netscape HTTP Cookie File"
      i = 1
      while (i <= n) {
        if ((t[i+1] == "TRUE" || t[i+1] == "FALSE") && t[i+2] ~ /^\// && (t[i+3] == "TRUE" || t[i+3] == "FALSE") && i + 6 <= n) {
          printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n", t[i], t[i+1], t[i+2], t[i+3], t[i+4], t[i+5], t[i+6]
          i += 7
        } else i++
      }
    }'
}

if [ ! -s "$COOKIES" ]; then
  if [ -n "$YT_COOKIES_B64" ]; then
    printf '%s' "$YT_COOKIES_B64" | base64 -d 2>/dev/null | normalisasi_cookie > "$COOKIES"
  elif [ -n "$YT_COOKIES" ]; then
    printf '%s' "$YT_COOKIES" | normalisasi_cookie > "$COOKIES"
  fi
fi
# Pakai cookie hanya kalau ada isinya selain baris judul
if [ -s "$COOKIES" ] && [ "$(wc -l < "$COOKIES")" -gt 1 ]; then
  TMPC="/tmp/yt-cookies-$$.txt"
  cp "$COOKIES" "$TMPC"
  set -- --cookies "$TMPC" "$@"
fi
if [ -n "$YTDLP_CLIENTS" ]; then
  set -- --extractor-args "youtube:player_client=$YTDLP_CLIENTS" "$@"
fi
if [ "$YTDLP_REMOTE_EJS" = "1" ]; then
  set -- --remote-components ejs:github "$@"
fi

ERR=$(mktemp)
"$REAL" "$@" 2>"$ERR"
CODE=$?
if [ "$CODE" -ne 0 ]; then
  cat "$ERR" >&2
fi
rm -f "$ERR" "$TMPC"
exit "$CODE"
