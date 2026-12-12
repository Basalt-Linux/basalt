#!/usr/bin/env python3
"""Basalt Portal — agent-ready aur development-ready pehla setup."""
import subprocess, threading
import gi
gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, GLib

AGENTS = [("opencode", "OpenCode"), ("claude", "Claude Code"), ("codex", "Codex"),
          ("goose", "Goose"), ("copilot", "GitHub Copilot CLI"),
          ("antigravity", "Antigravity CLI"), ("pi", "Pi")]
APPS = [("bitwarden", "Bitwarden"), ("discord", "Discord"), ("spotify", "Spotify"),
        ("telegram", "Telegram"), ("vscode", "VS Code")]
DEV = ["Git", "GitHub CLI", "Podman", "Distrobox", "tmux", "ripgrep", "jq", "fd", "Python", "Node"]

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
        logo = Gtk.Picture.new_for_filename("/usr/share/pixmaps/basalt-logo.png")
        logo.set_size_request(64, 64)
        side.append(logo)
        side.append(Gtk.Label(label="Basalt Linux 45"))
        self.stack = Gtk.Stack()
        for name, page in [("Welcome", self.welcome()), ("Agents", self.rows(AGENTS)),
                           ("Development", self.dev()), ("Apps", self.rows(APPS))]:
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
        self.status = Gtk.Label(label="", xalign=0)
        return box

    def welcome(self):
        box = self.page("Welcome to Basalt Linux 45",
            "Agent-ready aur development-ready. System toote to rollback tayyar.\n\n"
            "Basalt Linux loves KDE, and KDE loves Basalt Linux!")
        return box

    def dev(self):
        box = self.page("Development", "Ye tools pehle se tayyar milte hain.")
        for name in DEV:
            box.append(Gtk.Label(label=name + "  ·  tayyar", xalign=0))
        return box

    def rows(self, items):
        box = self.page("Agents" if items is AGENTS else "Apps",
            "Ek click mein lagao. Koi preinstall nahi." if items is AGENTS
            else "Roz istemal wali cheezein, ek click mein.")
        for ident, name in items:
            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
            row.append(Gtk.Label(label=name, xalign=0, hexpand=True))
            btn = Gtk.Button(label="Install")
            btn.connect("clicked", self.install, ident, name, btn)
            row.append(btn); box.append(row)
        box.append(self.status)
        return box

    def install(self, _btn, ident, name, btn):
        btn.set_sensitive(False); btn.set_label("Lag raha hai…")
        def run():
            r = subprocess.run(["/usr/libexec/basalt-install", ident],
                               capture_output=True, text=True)
            GLib.idle_add(btn.set_label, "Installed" if r.returncode == 0 else "Dobara koshish")
            GLib.idle_add(btn.set_sensitive, r.returncode != 0)
        threading.Thread(target=run, daemon=True).start()

app = Gtk.Application(application_id="org.basaltlinux.Portal")
app.connect("activate", lambda a: Portal(a).present())
app.run()
