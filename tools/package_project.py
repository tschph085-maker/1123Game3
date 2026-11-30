import pathlib,zipfile
root=pathlib.Path(__file__).resolve().parents[1]
dest=root/'DaxiMoneyAdventure.zip'
with zipfile.ZipFile(dest,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for p in sorted(root.rglob('*')):
  if not p.is_file() or p==dest:continue
  rel=p.relative_to(root)
  if any(x in ['.git','.godot','__pycache__'] for x in rel.parts):continue
  if p.suffix in ['.blend1','.tmp','.zip'] or '.DS_Store' in rel.parts:continue
  z.write(p,pathlib.Path('DaxiMoneyAdventure')/rel)
print(dest.name,dest.stat().st_size,'bytes')
