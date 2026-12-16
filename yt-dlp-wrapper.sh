#!/bin/sh
# Pembungkus yt-dlp. Kalau variable YT_COOKIES_B64 diisi (cookies.txt dalam base64),
# cookie dipakai untuk membantu saat YouTube menolak IP server
# ("Sign in to confirm you're not a bot"). Kosong = berjalan biasa.
COOKIES=/tmp/yt-cookies.txt
if [ -n "$YT_COOKIES_B64" ] && [ ! -s "$COOKIES" ]; then
  echo "$YT_COOKIES_B64" | base64 -d > "$COOKIES" 2>/dev/null
fi
if [ -s "$COOKIES" ]; then
  TMP="/tmp/yt-cookies-$$.txt"
  cp "$COOKIES" "$TMP"
  /usr/local/bin/yt-dlp-real --cookies "$TMP" "$@"
  CODE=$?
  rm -f "$TMP"
  exit $CODE
fi
exec /usr/local/bin/yt-dlp-real "$@"
