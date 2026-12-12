# Basalt Linux 45 — Build #2 (mukammal branding)
# Base: Fedora Kinoite 45 (Atomic, KDE Plasma). Ek hi repo, sab kuch isi mein.
FROM quay.io/fedora-ostree-desktops/kinoite:45

LABEL org.opencontainers.image.title="Basalt Linux"
LABEL org.opencontainers.image.version="45"
LABEL org.opencontainers.image.description="Basalt Linux 45 — Atomic Workflow, agent-ready workstation (Fedora Kinoite 45 base)"
LABEL org.opencontainers.image.source="https://github.com/Basalt-Linux/basalt"

# ---------- Assets (sab kuch pehle copy, dracut sab se aakhir mein) ----------
COPY system_files/ /
COPY branding/logo.png /tmp/basalt-logo.png
COPY branding/basalt-logo.svg /usr/share/pixmaps/basalt-logo.svg
COPY plymouth/basalt/ /usr/share/plymouth/themes/basalt/
COPY sddm/pixie/ /usr/share/sddm/themes/pixie/
COPY wallpapers/*.jpg /usr/share/backgrounds/basalt/
COPY sounds/login.wav /usr/share/sounds/basalt/login.wav
COPY welcome/ /tmp/basalt-welcome/
COPY portal/ /usr/share/basalt/portal/

# ---------- Packages: Plymouth script plugin, Urdu/Arabic fonts, fastfetch ----------
RUN set -eux; \
    dnf install -y \
        plymouth-plugin-script \
        sddm \
        google-noto-nastaliq-urdu-fonts \
        google-noto-sans-arabic-fonts \
        fastfetch \
        git gh podman distrobox tmux ripgrep jq fd-find \
        python3 nodejs npm python3-gobject gtk4; \
    dnf clean all; \
    rm -rf /var/cache/dnf /var/lib/dnf/history* /var/log/dnf*

# ---------- Pehchan: os-release (Universal Blue pattern) ----------
RUN set -eux; \
    sed -i \
        -e 's|^NAME=.*|NAME="Basalt Linux"|' \
        -e 's|^PRETTY_NAME=.*|PRETTY_NAME="Basalt Linux 45"|' \
        -e 's|^ID=.*|ID=basalt|' \
        -e 's|^VARIANT=.*|VARIANT="Atomic Workflow"|' \
        -e 's|^VARIANT_ID=.*|VARIANT_ID=basalt|' \
        -e 's|^VERSION_ID=.*|VERSION_ID=45|' \
        -e 's|^LOGO=.*|LOGO=basalt-logo|' \
        -e 's|^HOME_URL=.*|HOME_URL="https://basaltlinux.gitlab.io/"|' \
        -e 's|^DOCUMENTATION_URL=.*|DOCUMENTATION_URL="https://basaltlinux.gitlab.io/"|' \
        -e 's|^SUPPORT_URL=.*|SUPPORT_URL="https://github.com/Basalt-Linux/basalt"|' \
        -e 's|^BUG_REPORT_URL=.*|BUG_REPORT_URL="https://github.com/Basalt-Linux/basalt/issues"|' \
        -e 's|^CPE_NAME=.*|CPE_NAME="cpe:/o:basaltlinux:basalt:45"|' \
        -e 's|^ANSI_COLOR=.*|ANSI_COLOR="38;2;255;90;0"|' \
        -e '/^REDHAT_/d' \
        -e '/^VERSION_CODENAME=/d' \
        -e '/^ID_LIKE=/d' \
        -e '/^BOOTLOADER_NAME=/d' \
        -e '/^DEFAULT_HOSTNAME=/d' \
        /usr/lib/os-release; \
    printf '%s\n' \
        'ID_LIKE=fedora' \
        'BOOTLOADER_NAME="Basalt Linux"' \
        'DEFAULT_HOSTNAME=basalt' \
        >> /usr/lib/os-release; \
    grep -q '^LOGO=' /usr/lib/os-release || echo 'LOGO=basalt-logo' >> /usr/lib/os-release; \
    cat /usr/lib/os-release

# ID=basalt ke baad bhi EFI dir fedora hi rahe (Bluefin wala fix)
RUN set -eux; \
    if [ -f /usr/sbin/grub2-switch-to-blscfg ]; then \
        sed -i 's|^EFIDIR=.*|EFIDIR="fedora"|' /usr/sbin/grub2-switch-to-blscfg || true; \
    fi

# ---------- Logo har jagah (regular files; kuch symlink hote hain, pehle rm) ----------
RUN set -eux; \
    for dest in \
        /usr/share/pixmaps/basalt-logo.png \
        /usr/share/pixmaps/system-logo.png \
        /usr/share/pixmaps/fedora-logo.png \
        /usr/share/pixmaps/fedora-gdm-logo.png \
        /usr/share/icons/hicolor/256x256/places/distributor-logo.png \
        /usr/share/icons/hicolor/256x256/places/start-here.png \
        /usr/share/icons/hicolor/256x256/apps/basalt-logo.png; do \
        rm -f "$dest"; \
        install -D -m 0644 /tmp/basalt-logo.png "$dest"; \
    done; \
    rm -f /tmp/basalt-logo.png; \
    install -D -m 0644 /usr/share/pixmaps/basalt-logo.svg \
        /usr/share/icons/hicolor/scalable/places/distributor-logo.svg; \
    install -D -m 0644 /usr/share/pixmaps/basalt-logo.svg \
        /usr/share/icons/hicolor/scalable/places/start-here.svg; \
    install -D -m 0644 /usr/share/pixmaps/basalt-logo.svg \
        /usr/share/icons/hicolor/scalable/apps/basalt-logo.svg; \
    for theme in breeze breeze-dark; do \
        find /usr/share/icons/$theme \( -name 'distributor-logo*' -o -name 'start-here*' -o -name 'fedora-logo*' \) -delete 2>/dev/null || true; \
    done; \
    gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true; \
    gtk-update-icon-cache -f /usr/share/icons/breeze 2>/dev/null || true; \
    gtk-update-icon-cache -f /usr/share/icons/breeze-dark 2>/dev/null || true

# ---------- Wallpaper package (Plasma) + default wallpaper (naye users) ----------
COPY wallpapers/package/metadata.json /usr/share/wallpapers/Basalt/metadata.json
RUN set -eux; \
    install -D -m 0644 /usr/share/backgrounds/basalt/basalt-light-1.jpg \
        /usr/share/wallpapers/Basalt/contents/images/2048x1152.jpg; \
    install -D -m 0644 /usr/share/backgrounds/basalt/basalt-dark-1.jpg \
        /usr/share/wallpapers/Basalt/contents/images_dark/2048x1152.jpg; \
    defaults=/usr/share/plasma/look-and-feel/org.fedoraproject.fedora.desktop/contents/defaults; \
    if [ -f "$defaults" ]; then \
        sed -i 's|^Image=.*|Image=/usr/share/wallpapers/Basalt|' "$defaults" || true; \
    fi

# ---------- Plymouth theme default (config file se, container mein mehfooz) ----------
# /etc/plymouth/plymouthd.conf system_files se aa chuka hai (Theme=basalt).
# SDDM Pixie: /usr/lib/sddm/sddm.conf.d/10-basalt.conf system_files se aa chuka hai.
# Accent rang, lock screen, login sound, fastfetch: system_files se aa chuke hain.

# ---------- Login manager: Plasma Login Manager ki jagah SDDM (Pixie theme ke liye) ----------
RUN set -eux; \
    systemctl disable plasmalogin.service || true; \
    systemctl enable sddm.service; \
    ls -l /etc/systemd/system/display-manager.service

# ---------- Plasma Welcome: Fedora pages hatao, Basalt page lagao ----------
# Fedora ka plasma-welcome-fedora intro-customization.desktop aur extra-pages
# deta hai ("Welcome to Fedora"). Dono ko Basalt se badal do.
RUN set -eux; \
    rm -rf /usr/share/plasma/plasma-welcome/extra-pages; \
    install -D -m 0644 /tmp/basalt-welcome/intro-customization.desktop \
        /usr/share/plasma/plasma-welcome/intro-customization.desktop; \
    install -D -m 0644 /tmp/basalt-welcome/extra-pages/01-Basalt.qml \
        /usr/share/plasma/plasma-welcome/extra-pages/01-Basalt.qml; \
    install -D -m 0644 /tmp/basalt-welcome/basalt-loves-kde.svg \
        /usr/share/icons/hicolor/scalable/apps/basalt-loves-kde.svg; \
    rm -rf /tmp/basalt-welcome

# Welcome Center hatao: pehla chehra sirf Basalt Portal hai
RUN dnf remove -y plasma-welcome plasma-welcome-fedora && dnf clean all

# ---------- Phinger cursor (Fedora repos mein nahi, upstream release se) ----------
RUN set -eux; \
    curl -fsSL -o /tmp/phinger.tar.bz2 \
        https://github.com/phisch/phinger-cursors/releases/download/v2.2/phinger-cursors-variants.tar.bz2; \
    tar xjf /tmp/phinger.tar.bz2 -C /usr/share/icons \
        ./phinger-cursors-dark ./phinger-cursors-light; \
    rm -f /tmp/phinger.tar.bz2; \
    ls -d /usr/share/icons/phinger-cursors-dark /usr/share/icons/phinger-cursors-light

# ---------- Default user avatar (naye users) + faces picker ----------
RUN set -eux; \
    install -D -m 0644 /usr/share/pixmaps/basalt-logo.png /etc/skel/.face.icon; \
    install -D -m 0644 /usr/share/pixmaps/basalt-logo.png \
        /usr/share/pixmaps/faces/basalt-logo.png

# ---------- Basalt Portal installer ----------
RUN chmod +x /usr/libexec/basalt-install /usr/libexec/basalt-portal-firstboot /usr/bin/basalt

# ---------- GRUB menu timeout service ----------
RUN chmod +x /usr/libexec/basalt-grub-timeout && systemctl enable basalt-grub-timeout.service

# ---------- Initramfs dobara banao (Plymouth theme andar jaye) — SAB SE AAKHIR ----------
RUN set -eux; \
    kver=$(ls /usr/lib/modules | head -1); \
    env DRACUT_NO_XATTR=1 dracut -vf /usr/lib/modules/$kver/initramfs.img "$kver"

# ---------- Build ki jaanch ----------
RUN bootc container lint
