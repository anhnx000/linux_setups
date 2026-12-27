"""Render a sample GTK3 window offscreen with a given GTK theme and save it as PNG."""
import sys

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import GLib, Gtk  # noqa: E402

out = sys.argv[1]
theme = sys.argv[2] if len(sys.argv) > 2 else None
icons = sys.argv[3] if len(sys.argv) > 3 else "Yaru-blue-dark"
settings = Gtk.Settings.get_default()
if theme:
    settings.set_property("gtk-theme-name", theme)
settings.set_property("gtk-application-prefer-dark-theme", True)
settings.set_property("gtk-icon-theme-name", icons)

win = Gtk.OffscreenWindow()
outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
outer.get_style_context().add_class("background")  # OffscreenWindow lacks the class a real toplevel gets
hb = Gtk.HeaderBar(title="Xem trước", subtitle=f"GTK3 · {theme}")
hb.set_show_close_button(True)
hb.pack_start(Gtk.Button.new_from_icon_name("go-previous-symbolic", Gtk.IconSize.BUTTON))
hb.pack_end(Gtk.Button.new_from_icon_name("open-menu-symbolic", Gtk.IconSize.BUTTON))
outer.pack_start(hb, False, False, 0)

paned = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL)
side = Gtk.ListBox()
for i, (icon, name) in enumerate([("user-home-symbolic", "Home"), ("folder-documents-symbolic", "Documents"),
                                  ("folder-download-symbolic", "Downloads"), ("folder-pictures-symbolic", "Pictures")]):
    row = Gtk.ListBoxRow()
    b = Gtk.Box(spacing=8, margin=8)
    b.pack_start(Gtk.Image.new_from_icon_name(icon, Gtk.IconSize.MENU), False, False, 0)
    b.pack_start(Gtk.Label(label=name, xalign=0), True, True, 0)
    row.add(b)
    side.add(row)
    if i == 1:
        side.select_row(row)
side.set_size_request(180, -1)
paned.pack_start(side, False, False, 0)
paned.pack_start(Gtk.Separator(orientation=Gtk.Orientation.VERTICAL), False, False, 0)

grid = Gtk.Grid(column_spacing=12, row_spacing=12, margin=18)
grid.attach(Gtk.Label(label="Văn bản thường: đọc lâu không mỏi mắt.", xalign=0), 0, 0, 2, 1)
grid.attach(Gtk.Entry(text="Ô nhập liệu"), 0, 1, 1, 1)
grid.attach(Gtk.ComboBoxText(), 1, 1, 1, 1)
bb = Gtk.Box(spacing=8)
for label, cls in (("Nút thường", None), ("Nút chính", "suggested-action"), ("Xoá", "destructive-action")):
    b = Gtk.Button(label=label)
    if cls:
        b.get_style_context().add_class(cls)
    bb.pack_start(b, False, False, 0)
grid.attach(bb, 0, 2, 2, 1)
row3 = Gtk.Box(spacing=16)
for w in (Gtk.Switch(active=True), Gtk.CheckButton(label="Hộp chọn", active=True), Gtk.RadioButton(label="Lựa chọn")):
    row3.pack_start(w, False, False, 0)
grid.attach(row3, 0, 3, 2, 1)
grid.attach(Gtk.ProgressBar(fraction=0.62), 0, 4, 2, 1)
sc = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 1)
sc.set_value(40)
grid.attach(sc, 0, 5, 2, 1)
tv = Gtk.TextView()
tv.get_buffer().set_text("def hello():\n    return 'giao diện tối dịu mắt'\n")
tv.set_size_request(-1, 70)
frame = Gtk.Frame()
frame.add(tv)
grid.attach(frame, 0, 6, 2, 1)
paned.pack_start(grid, True, True, 0)
outer.pack_start(paned, True, True, 0)
win.add(outer)
win.set_default_size(760, 640)
win.show_all()


state = {"h": None, "stable": 0}


def snap():
    h = win.get_allocated_height()
    if h != state["h"]:
        state["h"], state["stable"] = h, 0
        win.queue_draw()
        return True
    state["stable"] += 1
    if state["stable"] < 3:
        win.queue_draw()
        return True
    win.get_pixbuf().savev(out, "png", [], [])
    print("size", win.get_allocated_width(), h)
    Gtk.main_quit()
    return False


GLib.timeout_add(400, snap)
Gtk.main()
print("saved", out)
