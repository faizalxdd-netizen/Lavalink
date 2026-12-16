# Server Lavalink untuk bot musik (deploy sebagai service terpisah di Railway)
# Tag :4 = Lavalink 4.x terbaru. Harus 4.2+ karena Discord mewajibkan enkripsi suara DAVE.
FROM ghcr.io/lavalink-devs/lavalink:4

USER root

# yt-dlp dipakai Lavalink untuk memutar YouTube. Plugin YouTube resmi sedang bermasalah
# sejak YouTube mengubah sistemnya (Agustus-September 2026), jadi YouTube lewat yt-dlp.
# Binary mandiri (tanpa Python). Build ulang / redeploy = otomatis ambil versi terbaru.
ADD https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_linux /usr/local/bin/yt-dlp-real
COPY yt-dlp-wrapper.sh /usr/local/bin/yt-dlp
RUN chmod a+rx /usr/local/bin/yt-dlp-real /usr/local/bin/yt-dlp

COPY --chown=lavalink:lavalink application.yml /opt/Lavalink/application.yml

USER lavalink
