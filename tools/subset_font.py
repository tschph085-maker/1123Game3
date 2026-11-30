"""pip install fonttools; pass original NotoSansTC variable font as first argument."""
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools import subset
from pathlib import Path
import sys
root=Path(__file__).resolve().parents[1]
font=instantiateVariableFont(TTFont(sys.argv[1]),{'wght':600},inplace=True)
text=''.join(f.read_text() for f in (root/'game').rglob('*') if f.suffix in ['.gd','.json','.godot'] and '.godot' not in f.parts)
text+=''.join(chr(i) for i in range(32,127))+'％＋－×÷＝→←★●✓元分徽章進度證書'
options=subset.Options();options.name_IDs=['*'];options.name_legacy=True
s=subset.Subsetter(options=options);s.populate(text=text);s.subset(font)
for rec in font['name'].names:
 if rec.nameID in [1,4,6]:rec.string={1:'Daxi TC',4:'Daxi TC Semibold',6:'DaxiTC-Semibold'}[rec.nameID].encode(rec.getEncoding(),errors='replace')
font.save(root/'game/assets/NotoSansTC.ttf')
