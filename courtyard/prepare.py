from pathlib import Path
from shutil import copy
import sys
game = Path(sys.argv[1])
here = Path(__file__).resolve().parent
dest = game / "courtyard"
dest.mkdir(exist_ok=True)
for name in ("Plaza.tscn", "plaza.gd", "check.gd", "preview.gd","density.gd","city_skin.gdshader"):
    copy(here / name, dest / name)
p = game / "project.godot"
p.write_text(p.read_text().replace("res://scenes/menu/LaunchMenu.tscn", "res://courtyard/Plaza.tscn").replace("[application]", "[application]\nrun/max_fps=60"))
preset = (here.parent / "export_presets.cfg").read_text()
(game / "export_presets.cfg").write_text(preset.replace('include_filter=""', 'include_filter="assets/city/urban_assembly/CREDITS.txt,assets/city/landscape/CREDITS.txt,assets/city/v45_art/README.md,assets/city/materials/source-manifest.json,assets/city/district_materials/source-manifest.json"'))
