from pathlib import Path
from PIL import Image, ImageOps, ImageDraw, ImageFont
import json
import html

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "assets" / "branding" / "discovery"
NAMES = {
    "icon-mouse-dash": ("Mouse Dash", "The pink-eared starter mouse leaps toward the viewer on turquoise."),
    "icon-knuckle-bump": ("Knuckle Bump", "The mouse and gorilla meet paw to fist."),
    "icon-wolf": ("Wolf at Sunset", "A blue-gray wolf raises its head in front of a golden sun."),
    "wide-speed-gym": ("Speed Gym", "A wolf sprints on a slatted treadmill in the outdoor gym."),
    "wide-strength-gym": ("Strength Gym", "A gorilla curls a barbell while a small mouse looks up."),
    "wide-first-meeting": ("First Meeting", "A tiny mouse and a crouching gorilla meet on the training lawn."),
}
def main():
    assets=[]
    for slug,(title,alt) in NAMES.items():
        source=OUT/"masters"/(slug+".png")
        icon=slug.startswith("icon-")
        target=OUT/("icons" if icon else "thumbnails")/(slug+(".png" if icon else ".jpg"))
        target.parent.mkdir(parents=True,exist_ok=True)
        size=(512,512) if icon else (1920,1080)
        with Image.open(source) as master:
            master_size=master.size
            ready=ImageOps.fit(master.convert("RGB"), size, method=Image.Resampling.LANCZOS)
            if icon:
                ready.save(target,optimize=True)
            else:
                ready.save(target, quality=94, subsampling=0, optimize=True,progressive=True)
        with Image.open(target) as check:
            check.load()
            assert check.size==size and (icon or target.stat().st_size < 3000000)
        assets.append(dict(id=slug,title=title,alt=alt,source=source.relative_to(OUT).as_posix(),file=target.relative_to(OUT).as_posix(),size=size,sourceSize=master_size,bytes=target.stat().st_size))
    (OUT/"manifest.json").write_text(json.dumps(dict(tool="Built-in ImageGen",assets=assets),indent=2))
    font=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf",19)
    board=Image.new("RGB",(990,485),"#111b25")
    draw=ImageDraw.Draw(board)
    for i,a in enumerate(assets):
        icon=a["id"].startswith("icon-")
        col=i%3
        x=17+col*324
        y=14 if icon else 263
        with Image.open(OUT/a["file"]) as im:
            board.paste(im.resize((184,184) if icon else (306,172),Image.Resampling.LANCZOS),(x,y))
            if icon:
                board.paste(im.resize((50,50),Image.Resampling.LANCZOS),(x+195,y+134))
        draw.text((x,y+(191 if icon else 178)),a["title"],font=font,fill="white")
    board.save(OUT/"preview.jpg",quality=95)
    def cards(items):
        return "".join('<figure><a href="'+a["file"]+'"><img src="'+a["file"]+'" width="'+str(a["size"][0])+'" height="'+str(a["size"][1])+'" alt="'+html.escape(a["alt"])+'"></a><figcaption>'+a["title"]+'</figcaption></figure>' for a in items)
    css="*{box-sizing:border-box}body{margin:0;background:#101720;color:#edf4f4;font:16px Arial,sans-serif}main{max-width:1320px;padding:clamp(20px,4vw,62px);margin:auto}h1{font-size:clamp(32px,5vw,64px);margin:0 0 .6em;letter-spacing:-.05em}h2{margin:2em 0 1em}section{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:1.3rem}figure{margin:0}img{display:block;width:100%;height:auto;border-radius:10px}figcaption{padding:.7em 0;font-weight:bold}a{color:#86e4d6}footer{margin-top:2em}@media(max-width:680px){.wide{grid-template-columns:1fr}.icons{gap:.5rem}figcaption{font-size:.85rem}}"
    (OUT/"index.html").write_text('<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Beast Evolution | Discovery artwork</title><style>'+css+'</style><main><h1>Beast Evolution</h1><h2>Game-page thumbnails</h2><section class="wide">'+cards(assets[3:])+'</section><h2>Game icons</h2><section class="icons">'+cards(assets[:3])+'</section><footer><a href="preview.jpg">View small-size comparison</a></footer></main></html>',encoding="utf8")

if __name__=="__main__":
    main()
