"""Package the three public artifacts from explicit project paths only."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from verify_notices import verify
from source_bundle import SOURCE, source_files
base=Path(__file__).resolve().parents[1]
dist=base/'release'
version='0.5.0'
win=dist/('windows-'+version)
site=dist/'site'
dest=dist/('SHA256SUMS-'+version+'.txt')
hashes=[]
def pack(key,folder,files):
    output=dist/f'Freedom-City-{version}-{key}.zip'
    items=sorted(set(files))
    for f in items:
        assert f.resolve().is_relative_to(folder.resolve()) and f.is_file(),f
        assert not any(s in f.relative_to(folder).parts for s in ('.tools','.godot','__pycache__','.git'))
        assert not f.name.startswith(('quay_','.env','export_credentials'))
    with ZipFile(output,'x',ZIP_DEFLATED,compresslevel=7) as z:
        for f in items:z.write(f,f.relative_to(folder).as_posix())
    with ZipFile(output) as z:
        assert z.testzip() is None
        for f in items:
            assert z.read(f.relative_to(folder).as_posix())==f.read_bytes()
    hashes.append(sha256(output.read_bytes()).hexdigest()+'  '+output.name)
    print(key,len(items),output.stat().st_size,'bytes verified')
web_files='index.html .nojekyll coast.css coast.jpg index.js launch.js sw.js engine.bin city.bin icon.png fc192.png fc512.png manifest.webmanifest index.audio.worklet.js index.audio.position.worklet.js Heebo.ttf Heebo-OFL.txt GODOT_NOTICES.txt ASSET_LICENSES.md'.split()
windows_files=['Freedom City.exe','Benchmark.cmd','Freedom City.ico','START_HERE.txt','ASSET_LICENSES.md','GODOT_NOTICES.txt','Heebo-OFL.txt']
web_files.extend(['social.jpg','LICENSE.txt',SOURCE])
windows_files.extend(['LICENSE',SOURCE])
sources=list(source_files())
sources.extend(f for f in (base/'docs/echo').iterdir() if f.suffix in {'.txt','.png'})
for f in sources:
    if f.suffix not in ['.ico','.jpg','.ttf','.png']:
        text=f.read_text(encoding='utf-8').lower()
        assert not any(('c:'+sep) in text for sep in ['/',chr(92)]),f
verify(site)
verify(win)
pack('Web',site,[site/f for f in web_files])
pack('Windows-x64',win,[win/f for f in windows_files])
pack('Source',base,sources)
with dest.open('x',encoding='ascii') as f:f.write(chr(10).join(hashes)+chr(10))
