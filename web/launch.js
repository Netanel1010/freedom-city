'use strict';
const $=id=>document.getElementById(id), canvas=$('game');
const bytes=__BYTES__;
let he=navigator.language.startsWith('he'), live=false,mode='title',idleTimer,locked=false,bridge,queued=null,paused=false;
const t=(en,iw)=>he?iw:en;
function locale(){
 document.documentElement.lang=he?'he':'en';
 document.documentElement.dir=he?'rtl':'ltr';
 $('lang').textContent=t('עברית','English');
 $('kicker').textContent=t('A WORLD OF YOUR OWN','עולם משלך');
 $('intro').textContent=t('Gather along the coast. Build a home for a new friend. Bring the old pier back to life.','אוספים חומרים בחוף, בונים בית לחבר חדש ומחזירים את המזח הישן לחיים.');
 $('play').textContent=t('Play now','לשחק עכשיו');
 $('full').textContent=document.fullscreenElement?t('Exit fullscreen','יציאה ממסך מלא'):t('⛶  Fullscreen','⛶  מסך מלא');
 $('out').textContent=t('Export save','ייצוא שמירה');
 $('in').textContent=t('Import save','ייבוא שמירה');
 $('how').textContent=$('guide').textContent=t('Controls','מקשים');
 $('source').textContent=t('Source','קוד מקור');
 $('art').textContent=t('Assets','נכסים');
 $('focus').textContent=t('Click to look around','לחיצה להפעלת המצלמה');
 $('meta').textContent=t('3D adventure   /   Single player   /   Keyboard + mouse','הרפתקה בתלת־ממד   /   שחקן יחיד   /   מקלדת ועכבר');
 $('list').replaceChildren();
 for(const [key,en,iw] of [['WASD','Move or drive','תנועה ונהיגה'],['Mouse','Look around','מבט חופשי'],['Shift / Space','Sprint / jump','ריצה וקפיצה'],['E / F','Interact / drive','פעולה וכניסה לרכב'],['B','Craft and build','יצירה ובנייה'],['J / M','Festival / map','פסטיבל ומפה'],['Tab','Bag','תיק'],['F1','Skip / replay first steps','דילוג או חזרה להדרכה'],['F3','FPS counter','מונה פריימים'],['Esc','Pause / save / transfer','השהיה ושמירות']]){
 const dt=document.createElement('dt'),dd=document.createElement('dd');dt.textContent=key;dd.textContent=t(en,iw);$('list').append(dt,dd);
 }
}
function toast(en,iw){$('hint').textContent=t(en,iw);$('hint').hidden=false;clearTimeout(idleTimer);idleTimer=setTimeout(()=>$('hint').hidden=true,5000)}
function look(){
 if(!live||mode!=='play'||document.pointerLockElement)return;
 try{canvas.focus();canvas.requestPointerLock()?.catch(()=>{$('focus').hidden=false})}catch{$('focus').hidden=false}
}
function setMode(next){
 mode=next;
 document.body.classList.toggle('playing',next==='play'||next==='event'||next==='evening');
 if(next!=='play'&&document.pointerLockElement)document.exitPointerLock();
 $('focus').hidden=next!=='play'||locked;
}
const tour=new URLSearchParams(location.search).get('benchmark');
const tourMode=['potato','high'].includes(tour);
window.Quay={
 finishTour(json){
  this.report=JSON.parse(json);
  this.report.wasm_capacity_bytes=this.memory?.()||null;
  $('out').hidden=false;
  $('out').textContent=t('Save benchmark','שמירת מדידה');
  $('out').onclick=()=>this.download(JSON.stringify(this.report,null,2),'Freedom-City-benchmark-');
  $('full').hidden=true;
  toast('Test complete • Save benchmark','הבדיקה הסתיימה • שמירת מדידה');
 },
 get he(){return he}, testing:new URLSearchParams(location.search).has('test'),tier:1,locked:false,
 register(send,take,free){bridge={send,take,free}},
 ready(persistent){
 live=true; $('start').hidden=true;document.body.classList.add('running');$('out').hidden=tourMode;$('in').hidden=tourMode;canvas.focus();setMode(mode);
 if(!persistent)toast('Browser storage unavailable. Export before leaving.','האחסון חסום. כדאי לייצא שמירה לפני היציאה.');
 else if(Quay.software&&!tourMode)toast('Software rendering detected. For smoother play, check browser graphics acceleration.','זוהה רינדור תוכנה. למשחק חלק יותר כדאי לבדוק אם האצת הגרפיקה בדפדפן פעילה.');
 if(!Quay.testing && 'serviceWorker' in navigator)navigator.serviceWorker.ready.then(r=>r.active?.postMessage('playable')).catch(()=>{});
 if(queued){const text=queued;queued=null;setTimeout(()=>bridge.take(text),300)}
 },
 mode:setMode,lock:look,message:toast,
 update(json){this.info=JSON.parse(json)},
 download(json,prefix='Freedom-City-'){ const url=URL.createObjectURL(new Blob([json],{type:'application/json'}));const a=document.createElement('a');a.href=url;a.download=prefix+Date.now()+'.json';a.click();setTimeout(()=>URL.revokeObjectURL(url),5000)},
 quit(){setTimeout(()=>location.reload(),1700)}
};
document.addEventListener('pointerlockchange',()=>{
 const was=locked;Quay.locked=locked=document.pointerLockElement===canvas;
 $('focus').hidden=locked||mode!=='play';
 if(was&&!locked&&mode==='play')bridge.free();
});
canvas.addEventListener('mousedown',look);$('focus').onclick=look;
$('out').onclick=()=>{bridge.send();canvas.focus()};
$('in').onclick=()=>$('file').click();
$('file').onchange=async()=>{
 const f=$('file').files[0];$('file').value='';if(!f)return;
 if(f.size>1048576)return toast('File too large','הקובץ גדול מדי');
 try{const text=await f.text();if(live){bridge.take(text);canvas.focus()}else{queued=text;launch()}}catch{toast('Cannot read save','לא ניתן לקרוא את הקובץ')}
};
$('full').hidden=!document.fullscreenEnabled;
$('full').onclick=async()=>{try{if(document.fullscreenElement)await document.exitFullscreen();else await document.documentElement.requestFullscreen();canvas.focus()}catch{toast('Allow fullscreen for this site','יש לאפשר מסך מלא לאתר')}};
document.addEventListener('fullscreenchange',locale);
$('guide').onclick=()=>$('help').showModal();$('close').onclick=()=>$('help').close();
$('lang').onclick=()=>{he=!he;locale()};locale();
let started=false,received=0;
function problem(error){
 console.error(error);
 $('loading').hidden=false;$('ready').hidden=false;$('meter').hidden=true;
 $('phase').textContent=String(error);
 $('play').textContent=t('Reload','רענון');$('play').onclick=()=>location.reload()
}
async function payload(name){
 const res=await fetch(name);
 if(!res.ok)throw Error(name+' HTTP '+res.status);
 const chunks=[], reader=res.body.getReader();
 for(;;){const {done,value}=await reader.read();if(done)break;
 chunks.push(value);received+=value.byteLength;
 const pct=Math.min(100,received*100/bytes);
 $('meter').value=pct;$('phase').textContent=pct>=100?t('Preparing 3D graphics… The first launch can take a little longer.','מכינים את הגרפיקה התלת־ממדית… ההפעלה הראשונה עשויה להימשך מעט יותר.'):Math.floor(pct)+'%   ·   '+(received/1e6).toFixed(1)+' / '+(bytes/1e6).toFixed(1)+' MB';
 }
 return new Response(new Blob(chunks).stream().pipeThrough(new DecompressionStream('gzip')));
}
async function launch(){
 if(started)return;started=true;
 try{
 if(location.protocol==='file:')throw Error(t('Open via HTTP or HTTPS. See the local launcher.','צריך שרת מקומי או אתר. ראו את הוראות ההפעלה.'));
 const gl=document.createElement('canvas').getContext('webgl2');
 if(!gl||!window.WebAssembly||!window.DecompressionStream||!canvas.requestPointerLock)throw Error(t('WebGL 2, WebAssembly, pointer lock and gzip decoding are required. Use a current desktop browser with hardware acceleration.','נדרש דפדפן מחשב עדכני עם האצת חומרה ותמיכה ב־WebGL 2, נעילת עכבר ו־WebAssembly.'));
 const debug=/Firefox/.test(navigator.userAgent)?null:gl.getExtension('WEBGL_debug_renderer_info');
 const gpu=debug?gl.getParameter(debug.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER);
 Quay.software=/SwiftShader|llvmpipe|softpipe|Software Rasterizer|Microsoft Basic Render/i.test(gpu);
 Quay.tier=Quay.software?-2:/RTX|Radeon RX|GeForce GTX/i.test(gpu)?1:0;
 gl.getExtension('WEBGL_lose_context')?.loseContext();
 $('ready').hidden=true;$('loading').hidden=false;$('lang').disabled=true;
 const script=document.createElement('script');script.src='index.js';
 const js=new Promise((ok,no)=>{script.onload=ok;script.onerror=no});
 document.head.append(script);
 const [wasm,pack]=await Promise.all([payload('engine.bin'),payload('city.bin').then(res=>res.arrayBuffer()),js]);
 Quay.wasm=wasm;
 const engine=new Engine({executable:'index',canvas,canvasResizePolicy:2,focusCanvasOnStart:true,args:['--main-pack','index.pck',...(tourMode?['--','--qa','--tour','--'+tour]:[])],onExit:()=>location.reload(),onPrintError:e=>console.error(e)});
 await engine.init('index');
 Quay.wasm=null;
 if(Quay.testing||tourMode)Quay.memory=()=>engine.rtenv?.HEAP8?.buffer.byteLength||0;
 await engine.preloadFile(pack,'index.pck');
 await engine.start();
 setTimeout(()=>{if(!live)problem(t('The 3D scene did not start. Check WebGL 2 and reload.','העיר לא עלתה. בדקו תמיכה ב־WebGL 2 ונסו מחדש.'))},45000);
 }catch(e){problem(e.message||t('Download failed. Reload to retry.','הטעינה נכשלה. יש לרענן.'))}
}
$('play').onclick=launch;
if('serviceWorker' in navigator && !Quay.testing)navigator.serviceWorker.register('./sw.js').catch(()=>{});
