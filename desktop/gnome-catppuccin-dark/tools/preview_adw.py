"""Render a sample libadwaita window (uses ~/.config/gtk-4.0/gtk.css) to PNG."""
import sys

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, GLib, Graphene, Gtk  # noqa: E402

out = sys.argv[1]


def build(app):
    win = Adw.ApplicationWindow(application=app, default_width=720, default_height=520)
    tv = Adw.ToolbarView()
    hb = Adw.HeaderBar()
    hb.set_title_widget(Adw.WindowTitle(title="Cài đặt", subtitle="libadwaita · GTK4"))
    hb.pack_start(Gtk.Button(icon_name="go-previous-symbolic"))
    hb.pack_end(Gtk.MenuButton(icon_name="open-menu-symbolic"))
    tv.add_top_bar(hb)
    page = Adw.PreferencesPage()
    g = Adw.PreferencesGroup(title="Giao diện", description="Tông tối dịu mắt cho làm việc lâu")
    r1 = Adw.SwitchRow(title="Chế độ tối", subtitle="Nền xám xanh, không đen tuyền", active=True)
    r2 = Adw.ActionRow(title="Night Light", subtitle="Giảm ánh sáng xanh buổi tối")
    r2.add_suffix(Gtk.Switch(active=True, valign=Gtk.Align.CENTER))
    r3 = Adw.EntryRow(title="Tên máy")
    r3.set_text("my-laptop")
    r4 = Adw.ComboRow(title="Cỡ chữ", model=Gtk.StringList.new(["Nhỏ", "Vừa", "Lớn"]))
    for r in (r1, r2, r3, r4):
        g.add(r)
    page.add(g)
    g2 = Adw.PreferencesGroup(title="Hành động")
    box = Gtk.Box(spacing=8)
    for label, cls in (("Huỷ", None), ("Lưu thay đổi", "suggested-action"), ("Xoá", "destructive-action")):
        b = Gtk.Button(label=label)
        if cls:
            b.add_css_class(cls)
        box.append(b)
    g2.add(box)
    lvl = Gtk.LevelBar(value=0.6)
    lvl.set_margin_top(12)
    g2.add(lvl)
    page.add(g2)
    tv.set_content(page)
    win.set_content(tv)
    win.present()

    def snap():
        w, h = win.get_width(), win.get_height()
        paint = Gtk.WidgetPaintable.new(win)
        snapshot = Gtk.Snapshot()
        paint.snapshot(snapshot, w, h)
        tex = win.get_native().get_renderer().render_texture(snapshot.to_node(), Graphene.Rect().init(0, 0, w, h))
        tex.save_to_png(out)
        print("saved", out, w, h)
        app.quit()
        return False

    GLib.timeout_add(1200, snap)


app = Adw.Application(application_id="local.preview.theme")
app.connect("activate", build)
app.run([])
