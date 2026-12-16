"""End-to-end play using browser keyboard, mouse and Godot read-only telemetry."""
from probe import *
import ast
browser=sys.argv[1] if len(sys.argv)>1 else 'chrome'
task=sys.argv[2] if len(sys.argv)>2 else 'walk'
def inf():
 return p.evaluate('Quay.info')
def key(k,wait=385):
 p.keyboard.press(k)
 p.wait_for_timeout(wait)
def until(expr):
 p.wait_for_function('()=>'+expr,timeout=4500)
def menu(k):
 p.wait_for_function('k=>Quay.info.menu.includes(k)',arg=k,timeout=4000)
 a=inf()
 x,y=a['buttons'][a['menu'].index(k)]
 p.mouse.click(1280*x,720*y)
 p.wait_for_timeout(400)
def hold(k,ms):
 p.keyboard.down(k)
 p.wait_for_timeout(ms)
 p.keyboard.up(k)
 p.wait_for_timeout(460)
def go(i,v):
 for n in range(6):
  q=inf()
  d=v-ast.literal_eval(q['pos'])[i]
  if abs(d)<.62:return
  hold(('ad' if i==0 else 'ws')[int(d>0)],min(9000,abs(d)*1000/4.82))
 assert abs(v-ast.literal_eval(inf()['pos'])[i])<1.3,inf()['pos']
def status():
 a=inf() or {}
 print(a.get('mode'),a.get('pos'),a.get('focus'),a.get('menu'),a.get('state',{}).get('supply'),a.get('piece'),a.get('cell'),a.get('valid'),flush=True)
def start():
 menu('new')
 if inf()['mode']=='confirm':menu('start')
 until('Quay.info.mode==="play"')
def walk():
 start()
 for i,v in enumerate([15.6,10.3,4.3,-.5]):
  go(2,v)
  status()
  key('e')
  assert inf()['state']['gathered']>i if i<3 else inf()['state']['bonds'][0]>0
 snap(p,browser+'-pip')
 key('b')
 menu('craft')
 menu('craft')
 assert inf()['state']['supply'][3]==4
 menu('back')
 go(0,2)
 go(2,40)
 go(0,22)
 key('b')
 menu('plans')
 menu('piece_0')
 key('r')
 status()
 assert inf()['valid']
 snap(p,browser+'-build')
 key('e')
 assert len(inf()['state']['built'])==1
 if inf()['piece']>=0:key('Escape')
 snap(p,browser+'-yard')
 key('Escape')
 menu('save')
 menu('save_1')
 key('Escape')
 with p.expect_download(timeout=4500) as download:
  p.click('#out',timeout=3000)
 path=out/(browser+'-sample.json')
 download.value.save_as(path)
 assert json.loads(path.read_text())
 p.set_input_files('#file',dict(name='bad.json',mimeType='application/json',buffer=b'{}'))
 p.wait_for_timeout(480)
 print('bad save:',p.locator('#hint').text_content())
 assert inf()['mode']=='pause'
 p.set_input_files('#file',str(path))
 menu('load_2')
 assert len(inf()['state']['built'])==1
 p.wait_for_timeout(2600)
 p.reload()
 boot(p)
 menu('load_0')
 assert len(inf()['state']['built'])==1
 key('Escape')
 menu('load')
 menu('load_1')
 assert len(inf()['state']['built'])==1
 print('gather, pet, craft, build, export, import, persistence OK')
def drive():
 start()
 go(2,11.5)
 go(0,-5.6)
 key('f')
 assert inf()['drive']
 a=inf()['pos']
 hold('w',1000)
 assert a!=inf()['pos']
 hold('Space',900)
 print('drive',a,inf()['pos'])
 key('f')
 assert not inf()['drive']
 key('F3')
 until('!Quay.info.show')
 key('F3')
 key('F4',2350)
 assert inf()['detail'] and inf()['show']
 snap(p,browser+'-fps')
 p.click('#focus',timeout=3500)
 until('!!document.pointerLockElement')
 a=inf()['yaw']
 p.mouse.move(350,200,steps=12)
 p.wait_for_timeout(500)
 print('yaw',a,inf()['yaw'])
 assert a!=inf()['yaw']
 key('c')
 until('Quay.info.first')
 key('Escape')
 until('Quay.info.mode==="pause"')
 menu('settings')
 menu('video')
 a=inf()['quality']
 menu('set_quality')
 # Switching on shadows and MSAA can stall a cold WebGL driver on first use.
 p.wait_for_function('previous=>Quay.info.quality!==previous',arg=a,timeout=45000)
 print('quality',a,inf()['quality'])
 assert a!=inf()['quality']
 menu('set_limit')
 until('Quay.info.cap===30')
 snap(p,browser+'-settings')
def measure():
 start()
 p.wait_for_timeout(2200)
 a=inf()
 t=time.monotonic()
 p.keyboard.down('w')
 p.wait_for_timeout(5000)
 p.keyboard.up('w')
 b=inf()
 dt=(b['ms']-a['ms'])/1000
 print('quality',b['quality'],'time',dt,'frames',b['drawn']-a['drawn'],'fps',(b['drawn']-a['drawn'])/dt,'last',b['fps'],'scale',b['scale'],'WASM',p.evaluate('Quay.memory()'),'pos',b['pos'],'calls',b['calls'])
 assert b['pos']!=a['pos']
 print('output level',p.evaluate('''()=>{return window.__meters.map(([type,m])=>{let x=new Float32Array(m.fftSize);m.getFloatTimeDomainData(x);return [type,m.context.state,Math.max(...x)-Math.min(...x)]})}'''))
 snap(p,browser+'-walk')
def offline():
 until("Quay.info.mode==='play'")
 hold('w',800)
 key('Escape')
 with p.expect_download(timeout=4500):p.click('#out',timeout=3000)
 p.evaluate('navigator.serviceWorker.ready.then(()=>true)')
 p.wait_for_timeout(2600)
 print('cached',p.evaluate("caches.keys().then(a=>caches.open(a[0])).then(c=>c.keys()).then(req=>req.map(r=>new URL(r.url).pathname))"))
 p.context.set_offline(True)
 p.reload()
 boot(p)
 until("Quay.info.mode==='play'")
 snap(p,'offline')
 print('offline launch OK')
with run(browser,offline=task=='offline') as p:
 try:
  if task=='measure':
   p.add_init_script("""window.__meters=[];let connect=AudioNode.prototype.connect;AudioNode.prototype.connect=function(dst,...a){if(dst===this.context.destination){window.__meter=this.context.createAnalyser();window.__meters.push([this.constructor.name,window.__meter]);connect.call(this,window.__meter)}return connect.call(this,dst,...a)}""")
   p.reload()
  if task=='drive':
   snap(p,'landing')
   p.click('#full',timeout=3000)
   until('!!document.fullscreenElement')
   p.click('#full')
   until('!document.fullscreenElement')
   print('Fullscreen OK')
  boot(p)
  print('resources',p.evaluate("performance.getEntriesByType('resource').reduce((a,b)=>a+b.encodedBodySize,0)"))
  globals()[task]()
  print('PASS',browser,task)
 finally:
  status()
  snap(p,browser+'-'+task+'-end')
