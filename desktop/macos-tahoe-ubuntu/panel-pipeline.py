#!/usr/bin/python3
"""Add or update the Blur my Shell pipeline used by the top bar.

Usage: panel-pipeline.py SCHEMA_DIR BRIGHTNESS

The other pipelines are kept. Highlights are compressed (contrast below 1 around a dark
centre) so the light top bar text stays readable over bright parts of the wallpaper.
"""
import subprocess
import sys

from gi.repository import GLib

SCHEMA = "org.gnome.shell.extensions.blur-my-shell"
PIPELINE = "pipeline_panel_wallpaper"
schema_dir, brightness = sys.argv[1], float(sys.argv[2])
gsettings = ["/usr/bin/gsettings", "--schemadir", schema_dir]

raw = subprocess.run(gsettings + ["get", SCHEMA, "pipelines"],
                     capture_output=True, text=True, check=True).stdout.strip()
current = GLib.Variant.parse(None, raw, None, None)
entry = GLib.Variant.parse(current.get_type(), f"""{{'{PIPELINE}': {{
    'name': <'Panel: wallpaper'>,
    'effects': <[
        <{{'type': <'dual_kawase_blur'>, 'id': <'effect_panel_wallpaper_blur'>,
          'params': <{{'unscaled_radius': <30>, 'brightness': <{brightness!r}>}}>}}>,
        <{{'type': <'luminosity'>, 'id': <'effect_panel_wallpaper_luminosity'>,
          'params': <{{'contrast': <0.6>, 'contrast_center': <0.22>,
                     'saturation_multiplicator': <1.0>}}>}}>
    ]>}}}}""", None, None)

items = [current.get_child_value(i) for i in range(current.n_children())]
items = [i for i in items if i.get_child_value(0).get_string() != PIPELINE]
items.append(entry.get_child_value(0))
merged = GLib.Variant.new_array(current.get_type().element(), items)
subprocess.run(gsettings + ["set", SCHEMA, "pipelines", merged.print_(False)], check=True)
