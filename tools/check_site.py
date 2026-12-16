"""Check the public landing, RTL, unsupported hardware and live save restoration."""
from probe import *
with run('chrome',offline=True) as p:
 p.click('#lang')
 assert p.evaluate('document.documentElement.dir')=='rtl'
 p.click('#guide')
 assert p.locator('#help').is_visible()
 p.click('#close')
 snap(p,'rtl')
 p.add_init_script("HTMLCanvasElement.prototype.getContext=()=>null")
 p.reload()
 p.click('#play')
 assert 'WebGL 2' in p.locator('#phase').inner_text()
 print('PASS controls, RTL and WebGL 2 error')
with run('chrome',offline=True) as p:
 p.click('#lang')
 boot(p)
 assert p.evaluate('Quay.info.mode')=='play'
 p.wait_for_timeout(1200)
 snap(p,'hebrew')
 p.keyboard.press('Escape')
 p.wait_for_timeout(600)
 with p.expect_download() as d:p.click('#out')
 path=out/'transfer.json'
 d.value.save_as(path)
 p.reload()
 p.set_input_files('#file',str(path))
 p.wait_for_function('Quay.info?.mode==="load"',timeout=35000)
 print('PASS Hebrew web start and pre-launch import')
