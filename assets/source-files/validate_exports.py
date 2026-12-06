from pathlib import Path
import json, collections, xml.etree.ElementTree as ET
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
m=json.loads((ROOT/'assets/branding/manifest.json').read_text()); errors=[]
for a in m['assets']:
 p=ROOT/a['export']; im=Image.open(p);im.verify();im=Image.open(p)
 ET.parse(ROOT/a['source'])
 if list(im.size)!=a['dimensions']:errors.append(str(p)+' dimensions')
 if a['purpose'] in ['ui-icons','rarity'] and (im.mode!='RGBA' or im.getextrema()[-1][0]!=0):errors.append(str(p)+' alpha')
 if a['purpose']=='thumbnails' and p.stat().st_size>=3_000_000:errors.append(str(p)+' exceeds 3MB')
report={'date':'2026-12-06','exports':len(m['assets']),'counts':dict(collections.Counter(a['purpose'] for a in m['assets'])),'errors':errors,'largestThumbnailBytes':max((ROOT/a['export']).stat().st_size for a in m['assets'] if a['purpose']=='thumbnails'),'runtimeTested':False}
(ROOT/'assets/branding/export-validation.json').write_text(json.dumps(report,indent=2)); print(json.dumps(report,indent=2))
assert not errors
