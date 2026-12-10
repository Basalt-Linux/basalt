# Basalt Linux

**Basalt Linux 45 — Atomic Workflow, agent-ready workstation.**

Basalt Linux ka Fedora edition: Fedora Atomic (Kinoite) base par KDE Plasma desktop, immutable system, rollback ke sath. Isi ek repo mein sab kuch hai — Containerfile, branding, settings, wallpapers.

## Base

- Fedora Kinoite 45 (Atomic / bootc image)
- Desktop: KDE Plasma
- Architecture: x86_64
- Image: `ghcr.io/basaltlinuxofficial/basalt:45`

## Test karna (Fedora Kinoite / Atomic par)

```
rpm-ostree rebase ostree-unverified-registry:ghcr.io/basaltlinuxofficial/basalt:45
```

Reboot ke baad Basalt Linux chalega. Wapas jana ho to rollback maujood hai.

## Halat

Abhi development mein hai — koi release abhi nahi hai. Pehchan (branding) mukammal ho rahi hai, agent-ready hissa is ke baad ayega.

Purani Debian wali line: https://basaltlinux.gitlab.io
