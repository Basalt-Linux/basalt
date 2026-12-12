#!/usr/bin/env python3
"""Basalt Portal — agent-ready aur development-ready pehla setup."""
import shutil, subprocess, threading
import gi
gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, GLib

# (id, naam, chalane wali command)
AGENTS = [("opencode", "OpenCode", "opencode"), ("claude", "Claude Code", "claude"),
          ("codex", "Codex", "codex"), ("goose", "Goose", "goose"),
          ("copilot", "GitHub Copilot CLI", "copilot"),
          ("antigravity", "Antigravity CLI", "agy"), ("pi", "Pi", "pi")]
APPS = [("bitwarden", "Bitwarden", "com.bitwarden.desktop"),
        ("discord", "Discord", "com.discordapp.Discord"),
        ("spotify", "Spotify", "com.spotify.Client"),
        ("telegram", "Telegram", "org.telegram.desktop"),
        ("vscode", "VS Code", "com.visualstudio.code")]
DEV = ["Git", "GitHub CLI", "Podman", "Distrobox", "tmux", "ripgrep", "jq", "fd", "Python", "Node"]

def agent_installed(cmd):
    return shutil.which(cmd) is not None

def app_installed(app_id):
    r = subprocess.run(["flatpak", "info", app_id], capture_output=True)
    return r.returncode == 0

class Portal(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title="Basalt Portal")
        self.set_default_size(860, 560)
        root = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL)
        self.set_child(root)
        side = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        side.set_size_request(200, -1)
        for m in ("set_margin_start", "set_margin_end", "set_margin_top", "set_margin_bottom"):
            getattr(side, m)(16)
        logo = Gtk.Image.new_from_file("/usr/share/pixmaps/basalt-logo.png")
        logo.set_pixel_size(64)
        side.append(logo)
        side.append(Gtk.Label(label="Basalt Linux 45"))
        self.stack = Gtk.Stack()
        for name, page in [("Welcome", self.welcome()), ("Agents", self.rows(AGENTS, True)),
                           ("Development", self.dev()), ("Apps", self.rows(APPS, False))]:
            self.stack.add_titled(page, name, name)
            btn = Gtk.Button(label=name)
            btn.connect("clicked", lambda _b, n=name: self.stack.set_visible_child_name(n))
            side.append(btn)
        root.append(side); root.append(self.stack)

    def page(self, title, sub):
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        for m in ("set_margin_start", "set_margin_end", "set_margin_top", "set_margin_bottom"):
            getattr(box, m)(24)
        t = Gtk.Label(label=title, xalign=0); t.add_css_class("title-1"); box.append(t)
        box.append(Gtk.Label(label=sub, xalign=0, wrap=True))
        return box

    def welcome(self):
        box = self.page("Welcome to Basalt Linux 45",
            "Agent-ready aur development-ready. System toote to rollback tayyar.\n\n"
            "Basalt Linux loves KDE, and KDE loves Basalt Linux!")
        for label, page in [("Agents lagao", "Agents"), ("Apps lagao", "Apps"),
                            ("Development tools dekho", "Development")]:
            btn = Gtk.Button(label=label)
            btn.connect("clicked", lambda _b, n=page: self.stack.set_visible_child_name(n))
            box.append(btn)
        return box

    def dev(self):
        box = self.page("Development", "Ye tools pehle se tayyar milte hain.")
        for name in DEV:
            box.append(Gtk.Label(label=name + "  ·  tayyar", xalign=0))
        btn = Gtk.Button(label="Terminal kholo")
        btn.connect("clicked", lambda _b: subprocess.Popen(["konsole"]))
        box.append(btn)
        return box

    def rows(self, items, is_agent):
        box = self.page("Agents" if is_agent else "Apps",
            "Ek click mein lagao, phir yahin se chalao. Koi preinstall nahi." if is_agent
            else "Roz istemal wali cheezein, ek click mein.")
        status = Gtk.Label(label="", xalign=0, wrap=True)
        for ident, name, cmd in items:
            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
            row.append(Gtk.Label(label=name, xalign=0, hexpand=True))
            btn = Gtk.Button()
            self.refresh(btn, ident, name, cmd, is_agent, status)
            row.append(btn); box.append(row)
        box.append(status)
        return box

    def refresh(self, btn, ident, name, cmd, is_agent, status):
        installed = agent_installed(cmd) if is_agent else app_installed(cmd)
        btn.set_sensitive(True)
        if installed:
            btn.set_label("Chalao")
            btn._handler = btn.connect("clicked", lambda _b: self.launch(cmd, is_agent))
        else:
            btn.set_label("Install")
            btn._handler = btn.connect("clicked", self.install, ident, name, cmd, is_agent, btn, status)

    def launch(self, cmd, is_agent):
        if is_agent:
            subprocess.Popen(["konsole", "-e", cmd])
        else:
            subprocess.Popen(["flatpak", "run", cmd])

    def install(self, _btn, ident, name, cmd, is_agent, btn, status):
        btn.set_sensitive(False); btn.set_label("Lag raha hai…")
        status.set_label(name + " lag raha hai, thoda intezar karo.")
        def run():
            r = subprocess.run(["/usr/libexec/basalt-install", ident],
                               capture_output=True, text=True)
            def done():
                if r.returncode == 0:
                    status.set_label(name + " lag gaya. Ab Chalao dabao.")
                    # purana handler hata kar naya lagao
                    btn.disconnect(btn._handler)
                    self.refresh(btn, ident, name, cmd, is_agent, status)
                else:
                    err = (r.stderr or r.stdout).strip().splitlines()
                    status.set_label(name + " nahi laga: " + (err[-1] if err else "wajah maloom nahi"))
                    btn.set_label("Dobara koshish"); btn.set_sensitive(True)
                return False
            GLib.idle_add(done)
        threading.Thread(target=run, daemon=True).start()

app = Gtk.Application(application_id="org.basaltlinux.Portal")
app.connect("activate", lambda a: Portal(a).present())
app.run()
