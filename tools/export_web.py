"""Reproducible export. python tools/export_web.py /path/to/godot /path/to/template.zip"""
import pathlib,subprocess,sys,re
root=pathlib.Path(__file__).resolve().parents[1]
godot=str(pathlib.Path(sys.argv[1]).resolve()) if '/' in sys.argv[1] else sys.argv[1]
template=str(pathlib.Path(sys.argv[2]).resolve()) if len(sys.argv)>2 else ''
config=root/'game/export_presets.cfg';original=config.read_text()
(root/'docs/play').mkdir(parents=True,exist_ok=True)
try:
 if template:config.write_text(re.sub(r'custom_template/release="[^"]*"',f'custom_template/release="{template}"',original))
 subprocess.run([godot,'--headless','--editor','--path',str(root/'game'),'--import'],check=True)
 subprocess.run([godot,'--headless','--path',str(root/'game'),'--script',str(root/'tests/run.gd')],check=True)
 subprocess.run([godot,'--headless','--path',str(root/'game'),'--export-release','Web'],check=True)
finally:config.write_text(original)
