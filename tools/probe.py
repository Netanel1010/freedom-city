from pathlib import Path
from playwright.sync_api import sync_playwright
import sys,os,time,json,threading,contextlib
from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
from functools import partial
root=Path(__file__).resolve().parents[1]
out=root/'.tools/web47'
out.mkdir(exist_ok=True,parents=True)
if hasattr(sys.stdout,'reconfigure'):sys.stdout.reconfigure(encoding='utf-8',errors='replace')
class Site(SimpleHTTPRequestHandler):
 def log_message(self,*args):pass
@contextlib.contextmanager
def run(browser='chrome',w=1280,h=720,offline=False):
 server=ThreadingHTTPServer(('127.0.0.1',0),partial(Site,directory=str(root/'release/site')))
 threading.Thread(target=server.serve_forever,daemon=True).start()
 with sync_playwright() as app:
  b=app.firefox.launch(headless=True) if browser=='firefox' else app.chromium.launch(channel=browser,headless=True)
  print(browser,b.version,flush=True)
  ctx=b.new_context(viewport={'width':w,'height':h},locale='en-US',accept_downloads=True)
  p=ctx.new_page()
  seen=set()
  p.on('console',lambda e:print('>',e.type,e.text[:450].encode('ascii','replace').decode(),flush=True) if e.type!='debug' and len(seen)<35 and e.text not in seen and not seen.add(e.text) else None)
  p.on('pageerror',lambda e:print('ERROR',str(e)[:450],flush=True) if str(e) not in seen and len(seen)<35 and not seen.add(str(e)) else None)
  p.on('requestfailed',lambda r:print('FAIL',r.url,r.failure,flush=True))
  p.goto('http://127.0.0.1:%d/'%server.server_port+('' if offline else '?test=1'))
  try:yield p
  finally:
   ctx.close()
   b.close()
   server.shutdown()
   server.server_close()
def boot(p):
 t=time.monotonic()
 p.click('#play')
 # A fresh graphics profile may spend tens of seconds compiling WebGL shaders.
 p.wait_for_function("window.Quay.info || document.querySelector('#meter').hidden",timeout=120000)
 if p.locator('#start').is_visible():
  raise RuntimeError(p.locator('#phase').inner_text())
 print('launch s',round(time.monotonic()-t,3), p.locator('#phase').text_content(),flush=True)
 print(p.evaluate('Quay.info?.mode'))
def snap(p,name):
 p.screenshot(path=str(out/(name+'.png')),timeout=15000)
if __name__=='__main__':
 with run(sys.argv[1] if len(sys.argv)>1 else 'chrome') as p:
  try:
   boot(p)
   p.wait_for_timeout(2400)
   print(p.evaluate('[Quay.info?.fps,Quay.info?.mode,Quay.memory?.()]'))
  finally:snap(p,'initial')
