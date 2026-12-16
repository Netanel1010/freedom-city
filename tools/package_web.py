"""Build static files from the official single-thread Web export."""
from pathlib import Path
from hashlib import sha256
import gzip, shutil, json, sys
from PIL import Image
from source_bundle import SOURCE, write_source
root=Path(__file__).resolve().parents[1]
raw=root/'.tools/web47'
out=root/'release/site'
web=root/'web'
out.mkdir(exist_ok=True,parents=True)
def write(name,content):
    (out/name).write_text(content,encoding='utf8',newline='\n')
def read(name):
    return (web/name).read_text(encoding='utf8')
size=0
for name,orig in [('engine.bin','index.wasm'),('city.bin','index.pck')]:
    data=gzip.compress((raw/orig).read_bytes(),compresslevel=7,mtime=0)
    (out/name).write_bytes(data)
    size+=len(data)
s=(raw/'index.js').read_text(encoding='utf8')
key='preloader.loadPromise(`${loadPath}.wasm`, size, true)'
assert s.count(key)==1
write('index.js',s.replace(key,'Promise.resolve(window.Quay.wasm)'))
write('launch.js',read('launch.js').replace('__BYTES__',str(size)))
for p in ['coast.css','index.html','manifest.webmanifest']:
    shutil.copyfile(web/p,out/p)
for p in ['index.audio.worklet.js','index.audio.position.worklet.js']:
    shutil.copyfile(raw/p,out/p)
for p in ['Heebo.ttf','Heebo-OFL.txt']:
    shutil.copyfile(root/'game/ui'/p,out/p)
shutil.copyfile(root/'docs/ASSET_LICENSES.md',out/'ASSET_LICENSES.md')
shutil.copyfile(root/'LICENSE',out/'LICENSE.txt')
shutil.copyfile(root/'licenses/GODOT_NOTICES.txt',out/'GODOT_NOTICES.txt')
shutil.copyfile(raw/'index.icon.png',out/'icon.png')
for sz in [192,512]:
    Image.open(out/'icon.png').resize((sz,sz),Image.Resampling.LANCZOS).save(out/f'fc{sz}.png')
cover=web/'coast.jpg'
shutil.copyfile(cover,out/cover.name)
shutil.copyfile(root/'docs/media/social.jpg',out/'social.jpg')
write('.nojekyll','')
write_source(out)
# Source is available on demand and never added to the offline game cache.
assets=sorted(p.name for p in out.iterdir() if p.name not in ('sw.js','.nojekyll','social.jpg',SOURCE) and p.is_file())
key=sha256((read('sw.js')+''.join(sha256((out/p).read_bytes()).hexdigest() for p in assets)).encode()).hexdigest()[:14]
write('sw.js',read('sw.js').replace('__KEY__',key).replace('__ASSETS__',json.dumps(assets)))
print('Build',key,'compressed payload',size,'static bytes',sum(p.stat().st_size for p in out.iterdir()))
