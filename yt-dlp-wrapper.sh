#!/bin/sh
# Pembungkus yt-dlp untuk Lavalink.
# - Kalau sukses: hanya hasil (JSON di stdout) yang diteruskan. Peringatan di stderr dibuang,
#   karena LavaSrc membaca keluarannya sebagai JSON dan gagal kalau ada teks lain.
# - Kalau gagal: pesan error ditampilkan supaya penyebabnya kelihatan (di log dan di bot).
# - YT_COOKIES_B64 (opsional): isi cookies.txt dalam base64, membantu kalau YouTube menolak IP server.
# - YTDLP_REMOTE_EJS=1 (opsional): izinkan yt-dlp mengunduh komponen EJS dari GitHub
#   (hanya perlu kalau muncul error soal "challenge solver").
REAL=/usr/local/bin/yt-dlp-real
COOKIES=/tmp/yt-cookies.txt
TMPC=""

if [ -n "$YT_COOKIES_B64" ] && [ ! -s "$COOKIES" ]; then
  echo "$YT_COOKIES_B64" | base64 -d > "$COOKIES" 2>/dev/null
fi
if [ -s "$COOKIES" ]; then
  TMPC="/tmp/yt-cookies-$$.txt"
  cp "$COOKIES" "$TMPC"
  set -- --cookies "$TMPC" "$@"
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
