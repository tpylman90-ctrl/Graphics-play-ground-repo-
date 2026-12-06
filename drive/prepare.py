"""Apply the playground overlay to a restored Neon Foundry open-world checkout."""
from pathlib import Path
import shutil
import sys

here = Path(__file__).resolve().parent
game = Path(sys.argv[1]).resolve()
scene = game / "scenes/garage/Walkthrough.tscn"
scene.write_text(scene.read_text().replace("world/drive_session.gd", "world/playground_drive.gd"))
shutil.copy(here / "playground_drive.gd", game / "scripts/world")
shutil.copy(here / "drive_smoke.gd", game / "tests")
project = game / "project.godot"
project.write_text(project.read_text().replace("res://scenes/menu/LaunchMenu.tscn", "res://scenes/garage/Walkthrough.tscn").replace("[application]", "[application]\nrun/max_fps=60"))
# Keep all in-game attribution files and use this app's own signing/package settings.
preset = (here.parent / "export_presets.cfg").read_text().replace('include_filter=""','include_filter="assets/*/CREDITS.txt,assets/**/CREDITS.txt,*.txt"')
(game / "export_presets.cfg").write_text(preset)

shutil.copy(here / "sightlines.gd", game / "scripts/world")
world = game / "scripts/world/practice_world.gd"
source = world.read_text()
source = source.replace("func _create_blocks() -> void:", 'const SIGHTLINES := preload("res://scripts/world/sightlines.gd")\n\nfunc _create_blocks() -> void:')
source = source.replace('            BATCH.build(self,data.far,', '            SIGHTLINES.install_occluders(self,data.far)\n            BATCH.build(self,data.far,')
source = source.replace('"detail":data.detail', '"facade_groups":SIGHTLINES.partition(data.detail),"detail":data.detail')
source = source.replace('    BATCH.build(parent,block_data[c].detail,"Street facade",false,block_data[c].finish)', '    for cell in block_data[c].facade_groups:\n        BATCH.build(parent,block_data[c].facade_groups[cell],"Street facade %s" % cell,false,block_data[c].finish)')
world.write_text(source)
project.write_text(project.read_text().replace("[rendering]", "[rendering]\nocclusion_culling/use_occlusion_culling=true"))
