# Basalt Linux — pehli test image
# Base: Fedora Kinoite 45, sirf yehi. Koi doosra base nahi.
FROM quay.io/fedora-ostree-desktops/kinoite:45

# Version: Fedora se match — Basalt 45 (leaning, final nahi)
LABEL org.opencontainers.image.title="Basalt Linux"
LABEL org.opencontainers.image.version="45"
LABEL org.opencontainers.image.description="Basalt Linux 45 — Fedora Kinoite 45 par based Atomic KDE desktop"

# Logo — asal Basalt logo, branding/ folder se
COPY branding/logo.png /usr/share/pixmaps/basalt-logo.png

# Naam + pehchan — Settings > About aur terminal mein dikhega
RUN echo 'NAME="Basalt Linux"' >> /usr/lib/os-release && \
    echo 'PRETTY_NAME="Basalt Linux 45"' >> /usr/lib/os-release && \
    echo 'VARIANT="Basalt Linux"' >> /usr/lib/os-release && \
    echo 'VARIANT_ID=basalt' >> /usr/lib/os-release

# Computer ka naam
RUN echo "basalt" > /etc/hostname

# Build ki jaanch
RUN bootc container lint
