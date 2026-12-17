# Server Lavalink untuk bot musik (deploy sebagai service terpisah di Railway)
# Tag :4 = Lavalink 4.x terbaru. Harus 4.2+ karena Discord mewajibkan enkripsi suara DAVE.
FROM ghcr.io/lavalink-devs/lavalink:4

USER root

# YouTube sekarang wajib punya "JavaScript runtime" (Deno) + komponen yt-dlp-ejs, kalau tidak
# lagu bisa ditemukan tapi gagal diputar ("Requested format is not available").
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-pip unzip ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# yt-dlp dengan ekstra "default" (sudah termasuk yt-dlp-ejs).
RUN pip3 install --no-cache-dir --break-system-packages -U "yt-dlp[default]" \
 || pip3 install --no-cache-dir -U "yt-dlp[default]"
RUN mv /usr/local/bin/yt-dlp /usr/local/bin/yt-dlp-real
COPY yt-dlp-wrapper.sh /usr/local/bin/yt-dlp
RUN chmod a+rx /usr/local/bin/yt-dlp

# Deno (runtime JavaScript yang dicari yt-dlp)
ADD https://github.com/denoland/deno/releases/latest/download/deno-x86_64-unknown-linux-gnu.zip /tmp/deno.zip
RUN unzip -o /tmp/deno.zip -d /usr/local/bin && chmod a+rx /usr/local/bin/deno && rm /tmp/deno.zip

# Folder cache yang bisa ditulis oleh user "lavalink"
ENV DENO_DIR=/tmp/deno XDG_CACHE_HOME=/tmp/.cache

# Cek saat build: kalau salah satu gagal, build berhenti dan error-nya kelihatan di log
RUN yt-dlp-real --version && deno --version

COPY --chown=lavalink:lavalink application.yml /opt/Lavalink/application.yml

USER lavalink
