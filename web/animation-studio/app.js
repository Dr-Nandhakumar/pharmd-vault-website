/* Pharm.D Vault Animation Studio — browser-local schematic authoring. */
const $=id=>document.getElementById(id), canvas=$('stage'), ctx=canvas.getContext('2d');
const kinds=['cell','capsule','particle','molecule','vessel','red-cell','receptor','arrow','label'];
const typeNames={cell:'Cell',capsule:'Capsule / ligand',particle:'Particle',molecule:'Molecule',vessel:'Blood vessel', 'red-cell':'Red blood cell',receptor:'Membrane receptor',arrow:'Arrow',label:'Text label'};
let scene,selected=null,time=0,playing=false,recording=false,previous=0,undo=[],redo=[],drag=null;
const clone=o=>JSON.parse(JSON.stringify(o)), clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
function object(type,x=450,y=300){const colors={cell:'#59b99b',capsule:'#d5a738',particle:'#36a5cb',molecule:'#477ed0',vessel:'#c45a63','red-cell':'#cb4656',receptor:'#5b9f81',arrow:'#d5a738',label:'#24483c'};return {id:crypto.randomUUID(),type,label:type==='label'?'Your explanation':(typeNames[type]||type),x,y,ex:x+180,ey:y,size:type==='vessel'?160:type==='receptor'?90:type==='red-cell'?38:65,color:colors[type]||'#399d85',animate:false,path:'line',ease:'smooth',start:0,end:Math.min(8,scene?.duration||10)};}
function template(name){
 const cell=object('cell',700,320), particle=object('particle',190,315);
 cell.size=175; particle.size=24; particle.animate=true; particle.ex=690; particle.end=8;
 let objects=[cell,particle],title='A journey through the cell',caption='Illustrative motion only. Add a concise explanation and review it before sharing.';
 if(name==='flow'){
  const vessel=object('vessel',600,330); vessel.size=165;
  const cells=[0,1,2].map((n)=>{const c=object('red-cell',230,315+(n-1)*35);c.size=30;c.animate=true;c.ex=930;c.ey=c.y;c.start=n*.7;c.end=8+n*.7;return c;});
  objects=[vessel,...cells];title='Cells moving through a vessel';caption='Illustrative blood-flow scene. Motion is schematic and does not represent measured physiology.';
 }
 if(name==='binding'){
  const receptor=object('receptor',710,390);receptor.size=105;receptor.label='Membrane receptor';
  const ligand=object('capsule',235,245);ligand.size=31;ligand.label='Ligand';ligand.animate=true;ligand.ex=700;ligand.ey=275;ligand.path='arc';ligand.end=6;
  objects=[receptor,ligand];title='Ligand meets receptor';caption='A simplified teaching illustration of molecular recognition. It does not model binding kinetics or predict clinical effects.';
 }
 if(name==='blank'){objects=[];title='Untitled animation';caption='';}
 return {version:1,title,caption,duration:10,renderStyle:'studio',objects};
}
function status(s){$('status').textContent=s;}
function remember(){undo.push(clone(scene));if(undo.length>60)undo.shift();redo=[];}
function persist(){try{localStorage.setItem('vault-animation-v1',JSON.stringify(scene));}catch{status('Browser storage is unavailable. Use Save project to keep your work.');}}
function pos(o,t){let p=o.animate?clamp((t-o.start)/(o.end-o.start),0,1):0;if(o.ease==='smooth')p=p*p*(3-2*p);return {x:o.x+(o.ex-o.x)*p,y:o.y+(o.ey-o.y)*p-(o.path==='arc'?Math.sin(Math.PI*p)*100:0)};}
function draw(clean=false){
 const studio=(scene.renderStyle||'studio')==='studio';
 const parse=c=>{const n=parseInt(c.slice(1),16);return [(n>>16)&255,(n>>8)&255,n&255];};
 const shade=(color,amount)=>{const rgb=parse(/^#[0-9a-f]{6}$/i.test(color)?color:'#399d85');return 'rgb('+rgb.map(v=>clamp(Math.round(v+amount),0,255)).join(',')+')';};
 const radial=(x,y,r,color)=>{if(!studio)return color;const g=ctx.createRadialGradient(x-r*.36,y-r*.45,r*.04,x,y,r*1.1);g.addColorStop(0,shade(color,72));g.addColorStop(.38,color);g.addColorStop(1,shade(color,-70));return g;};
 const sphere=(x,y,r,color)=>{ctx.fillStyle=radial(x,y,r,color);ctx.beginPath();ctx.arc(x,y,r,0,Math.PI*2);ctx.fill();if(studio){ctx.fillStyle='rgba(255,255,255,.46)';ctx.beginPath();ctx.ellipse(x-r*.3,y-r*.38,r*.16,r*.09,-.5,0,Math.PI*2);ctx.fill();}};
 const bg=ctx.createLinearGradient(0,0,0,675);bg.addColorStop(0,studio?'#eaf4ef':'#fbfcf7');bg.addColorStop(1,'#fbfcf7');ctx.fillStyle=bg;ctx.fillRect(0,0,1200,675);
 if(studio){const glow=ctx.createRadialGradient(930,180,12,930,180,430);glow.addColorStop(0,'rgba(206,228,211,.32)');glow.addColorStop(1,'rgba(255,255,255,0)');ctx.fillStyle=glow;ctx.fillRect(0,0,1200,620);}
 ctx.fillStyle='#204f40';ctx.font='bold 27px system-ui';ctx.fillText(scene.title,35,48,1120);ctx.font='13px system-ui';ctx.fillStyle='#7c897b';ctx.fillText('PHARM.D VAULT / DIMENSIONAL VISUAL LAB · 2.5D TEACHING ART',35,74);
 for(const o of scene.objects){
  const p=pos(o,time),s=o.size;
  if(!clean&&!playing&&o.id===selected&&o.animate){ctx.save();ctx.strokeStyle='#b99540';ctx.setLineDash([8,7]);ctx.beginPath();for(let i=0;i<=60;i++){const v=pos(o,o.start+(o.end-o.start)*i/60);i?ctx.lineTo(v.x,v.y):ctx.moveTo(v.x,v.y);}ctx.stroke();ctx.restore();}
  ctx.save();ctx.translate(p.x,p.y);
  if(studio){ctx.shadowColor='rgba(17,47,37,.17)';ctx.shadowBlur=16;ctx.shadowOffsetY=7;}
  ctx.fillStyle=o.color;ctx.strokeStyle=o.color;ctx.lineWidth=4;
  switch(o.type){
   case 'cell':{
    ctx.beginPath();ctx.ellipse(0,0,s,s*.78,0,0,Math.PI*2);ctx.fillStyle=radial(0,0,s,o.color);ctx.fill();ctx.shadowColor='transparent';ctx.strokeStyle=shade(o.color,-32);ctx.lineWidth=studio?7:3;ctx.stroke();
    if(studio){ctx.strokeStyle='rgba(255,255,255,.62)';ctx.lineWidth=2;ctx.beginPath();ctx.ellipse(-s*.06,-s*.08,s*.88,s*.65,-.25,3.75,5.75);ctx.stroke();}
    sphere(-s*.08,0,s*.32,'#8068ad');sphere(-s*.06,-s*.04,s*.17,'#b8a7dc');
    for(const [mx,my,rot] of [[-.55,-.32,-.35],[.52,.42,.5]]){ctx.save();ctx.translate(mx*s,my*s);ctx.rotate(rot);ctx.fillStyle=radial(0,0,s*.22,'#e5a94d');ctx.beginPath();ctx.ellipse(0,0,s*.23,s*.12,0,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#a76036';ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(-s*.13,0);ctx.bezierCurveTo(-s*.07,-s*.1,0,s*.1,s*.07,0);ctx.bezierCurveTo(s*.13,-s*.08,s*.17,s*.05,s*.19,0);ctx.stroke();ctx.restore();}
    ctx.strokeStyle='#c87991';ctx.lineWidth=4;for(let j=0;j<3;j++){ctx.beginPath();ctx.moveTo(s*.36,-s*.23+j*8);ctx.bezierCurveTo(s*.48,-s*.36+j*8,s*.62,-s*.07+j*8,s*.72,-s*.2+j*8);ctx.stroke();}
    ctx.fillStyle='#c87991';for(let j=0;j<3;j++){ctx.beginPath();ctx.arc(s*(.39+j*.12),-s*.39,4,0,7);ctx.fill();}
    break;
   }
   case 'capsule':{
    ctx.rotate(-.42);const w=s*1.9,h=s*.78;
    ctx.beginPath();ctx.roundRect(-w/2,-h/2,w,h,h/2);ctx.fillStyle=radial(0,0,w*.7,o.color);ctx.fill();ctx.strokeStyle=shade(o.color,-34);ctx.lineWidth=studio?2:1;ctx.stroke();
    ctx.save();ctx.beginPath();ctx.roundRect(-w/2,-h/2,w,h,h/2);ctx.clip();ctx.fillStyle=studio?'#fff5d9':'#fff8e7';ctx.fillRect(0,-h/2,w/2,h);
    ctx.fillStyle=studio?'rgba(255,255,255,.45)':'rgba(255,255,255,.2)';ctx.fillRect(-w/2,-h/2,w,h*.18);ctx.restore();
    ctx.strokeStyle='#a7822d';ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(0,-h*.44);ctx.lineTo(0,h*.44);ctx.stroke();break;
   }
   case 'particle':sphere(0,0,s*.52,o.color);break;
   case 'red-cell':{
    const r=s*.72;ctx.beginPath();ctx.ellipse(0,0,r,r*.67,0,0,Math.PI*2);ctx.fillStyle=radial(0,-r*.08,r,o.color);ctx.fill();
    ctx.strokeStyle=shade(o.color,-48);ctx.lineWidth=studio?3:1;ctx.stroke();
    const inner=ctx.createRadialGradient(-r*.12,-r*.05,1,0,0,r*.63);inner.addColorStop(0,studio?'rgba(83,17,32,.5)':'rgba(83,17,32,.22)');inner.addColorStop(.6,'rgba(125,31,47,.22)');inner.addColorStop(1,'rgba(255,170,170,.22)');ctx.fillStyle=inner;ctx.beginPath();ctx.ellipse(0,0,r*.58,r*.37,0,0,Math.PI*2);ctx.fill();
    if(studio){ctx.strokeStyle='rgba(255,220,215,.62)';ctx.lineWidth=3;ctx.beginPath();ctx.ellipse(-r*.04,-r*.13,r*.73,r*.47,-.12,3.5,5.45);ctx.stroke();}break;
   }
   case 'vessel':{
    const w=s*2.45,h=s*.86;ctx.fillStyle=studio?'rgba(160,61,77,.19)':'rgba(160,61,77,.12)';ctx.beginPath();ctx.roundRect(-w/2,-h/2,w,h,h/2);ctx.fill();
    ctx.fillStyle=studio?ctx.createLinearGradient(0,-h/2,0,h/2):'rgba(255,250,244,.96)';if(studio){const g=ctx.createLinearGradient(0,-h/2,0,h/2);g.addColorStop(0,'rgba(255,255,255,.8)');g.addColorStop(.28,'rgba(250,236,229,.85)');g.addColorStop(1,'rgba(173,59,77,.28)');ctx.fillStyle=g;}
    ctx.beginPath();ctx.roundRect(-w/2+8,-h/2+10,w-16,h-20,(h-20)/2);ctx.fill();ctx.strokeStyle=studio?'rgba(155,57,71,.78)':'#ba5967';ctx.lineWidth=studio?5:3;ctx.stroke();
    ctx.strokeStyle='rgba(255,255,255,.62)';ctx.lineWidth=studio?5:2;ctx.beginPath();ctx.moveTo(-w*.38,-h*.28);ctx.bezierCurveTo(-w*.1,-h*.38,w*.18,-h*.23,w*.4,-h*.3);ctx.stroke();break;
   }
   case 'molecule':{
    const atoms=[[-s*.68,-s*.48,s*.2,'#4e91d1'],[s*.68,-s*.48,s*.2,'#d87866'],[0,s*.67,s*.22,'#e2b348'],[0,0,s*.27,'#7e6abe']];
    ctx.lineCap='round';for(let i=0;i<3;i++){const [x,y]=atoms[i];ctx.strokeStyle=studio?'#9baeb4':'#9ea9a0';ctx.lineWidth=10;ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(0,0);ctx.stroke();ctx.strokeStyle='#ffffffaa';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(x,y-2);ctx.lineTo(0,-2);ctx.stroke();}
    for(const [x,y,r,c] of atoms)sphere(x,y,r,c);break;
   }
   case 'receptor':{
    const w=s*1.7,top=-s*.23,bot=s*.27;
    ctx.strokeStyle=studio?'rgba(74,145,119,.52)':'rgba(74,145,119,.26)';ctx.lineWidth=5;
    for(const y of [top,bot])for(let i=-4;i<=4;i++){const x=i*s*.19;ctx.beginPath();ctx.arc(x,y,4,0,Math.PI*2);ctx.stroke();ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(x+(i%2?0:s*.08),y+(y<0?-s*.1:s*.1));ctx.stroke();}
    ctx.fillStyle=studio?'rgba(111,183,153,.25)':'rgba(111,183,153,.12)';ctx.fillRect(-w/2,top,w,bot-top);
    ctx.shadowColor=studio?'rgba(31,75,58,.24)':'transparent';ctx.shadowBlur=studio?10:0;
    ctx.strokeStyle='#33876d';ctx.lineWidth=s*.22;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(0,-s*.48);ctx.bezierCurveTo(-s*.06,-s*.34,s*.05,-s*.2,0,-s*.08);ctx.bezierCurveTo(-s*.1,s*.04,-s*.05,s*.17,0,s*.26);ctx.lineTo(0,s*.55);ctx.stroke();
    ctx.shadowColor='transparent';ctx.fillStyle='#b99648';ctx.beginPath();ctx.moveTo(-s*.2,-s*.52);ctx.lineTo(0,-s*.76);ctx.lineTo(s*.2,-s*.52);ctx.lineTo(s*.1,-s*.4);ctx.lineTo(-s*.1,-s*.4);ctx.closePath();ctx.fill();break;
   }
   case 'arrow':{
    const g=studio?ctx.createLinearGradient(-s,0,s,0):o.color;if(studio){g.addColorStop(0,shade(o.color,-12));g.addColorStop(1,shade(o.color,35));}ctx.strokeStyle=g;ctx.fillStyle=g;ctx.lineWidth=studio?12:6;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(-s,0);ctx.lineTo(s*.62,0);ctx.stroke();ctx.beginPath();ctx.moveTo(s,-s*.3);ctx.lineTo(s,s*.3);ctx.lineTo(s*.58,0);ctx.closePath();ctx.fill();break;
   }
   case 'label':break;
  }
  ctx.shadowColor='transparent';ctx.fillStyle='#24483c';ctx.font=(o.type==='label'?Math.max(16,s*.45):17)+'px system-ui';ctx.textAlign='center';ctx.fillText(o.label,0,o.type==='label'?0:s+26,400);
  if(!clean&&o.id===selected){ctx.strokeStyle='#bd9235';ctx.lineWidth=2;ctx.setLineDash([4,4]);ctx.strokeRect(-s-10,-s-10,2*s+20,2*s+50);}
  ctx.restore();
 }
 ctx.fillStyle='#526657';ctx.font='18px system-ui';ctx.fillText(scene.caption,35,640,1130);
}
function refresh(){const o=scene.objects.find(o=>o.id===selected);$('title').value=scene.title;$('sceneName').textContent=scene.title;$('caption').value=scene.caption;$('duration').value=scene.duration;$('renderStyle').value=scene.renderStyle||'studio';$('scrub').max=scene.duration;$('fields').disabled=!o||recording;$('empty').hidden=!!o;$('undo').disabled=!undo.length||recording;$('redo').disabled=!redo.length||recording;$('layers').replaceChildren();for(const item of scene.objects){const b=document.createElement('button');b.textContent=item.label||item.type;b.className=item.id===selected?'selected':'';b.onclick=()=>{if(recording)return;selected=item.id;refresh();};$('layers').append(b);}if(o)for(const key of ['label','color','size','x','y','ex','ey','animate','path','ease','start','end']){if(key==='animate')$(key).checked=o[key];else $(key).value=o[key];}draw();}
function changed(){persist();refresh();}
function stop(){playing=false;$('play').textContent='▶ Play';}
for(const type of kinds){const b=document.createElement('button');b.textContent='+ '+(typeNames[type]||type);b.onclick=()=>{if(recording)return;if(scene.objects.length>=80)return status('Maximum 80 objects per scene.');remember();const o=object(type);scene.objects.push(o);selected=o.id;changed();};$('library').append(b);}
for(const key of ['label','color','size','x','y','ex','ey','animate','path','ease','start','end'])$(key).onchange=()=>{const o=scene.objects.find(o=>o.id===selected);if(!o||recording)return;remember();o[key]=key==='animate'?$(key).checked:['label','color','path','ease'].includes(key)?$(key).value:Number($(key).value);o.size=clamp(o.size,15,180);for(const k of ['x','ex'])o[k]=clamp(o[k],0,1200);for(const k of ['y','ey'])o[k]=clamp(o[k],0,675);o.start=clamp(o.start,0,scene.duration-.5);o.end=clamp(o.end,o.start+.5,scene.duration);changed();};
for(const key of ['title','caption','duration'])$(key).onchange=()=>{if(recording)return;remember();scene[key]=key==='duration'?clamp(Number($(key).value)||10,2,60):$(key).value;if(key==='duration'){for(const o of scene.objects){o.start=Math.min(o.start,scene.duration-.5);o.end=clamp(o.end,o.start+.5,scene.duration);}time=Math.min(time,scene.duration);}changed();};
$('renderStyle').onchange=()=>{if(recording)return;remember();scene.renderStyle=$('renderStyle').value;changed();};
$('load').onclick=()=>{if(recording||!confirm('Replace this scene? You can Undo, or save your project first.'))return;remember();stop();scene=template($('template').value);selected=null;time=0;changed();};
$('undo').onclick=()=>{if(!undo.length||recording)return;redo.push(clone(scene));scene=undo.pop();selected=null;stop();time=0;changed();};$('redo').onclick=()=>{if(!redo.length||recording)return;undo.push(clone(scene));scene=redo.pop();selected=null;time=0;changed();};
$('duplicate').onclick=()=>{if(recording||scene.objects.length>=80)return;const o=scene.objects.find(o=>o.id===selected);if(!o)return;remember();const n={...o,id:crypto.randomUUID(),x:clamp(o.x+25,0,1200),y:clamp(o.y+25,0,675)};scene.objects.push(n);selected=n.id;changed();};$('delete').onclick=()=>{if(recording)return;remember();scene.objects=scene.objects.filter(o=>o.id!==selected);selected=null;changed();};
$('play').onclick=()=>{if(recording)return;if(playing)stop();else{if(time>=scene.duration)time=0;playing=true;$('play').textContent='Ⅱ Pause';}};$('reset').onclick=()=>{if(recording)return;stop();time=0;draw();};$('scrub').oninput=()=>{if(recording)return;stop();time=Number($('scrub').value);draw();};
function point(e){const r=canvas.getBoundingClientRect();return {x:(e.clientX-r.left)*1200/r.width,y:(e.clientY-r.top)*675/r.height};}
canvas.onpointerdown=e=>{if(recording)return;stop();const p=point(e);const o=[...scene.objects].reverse().find(o=>{const v=pos(o,time);return Math.abs(p.x-v.x)<(o.type==='vessel'?o.size*2:o.size+15)&&Math.abs(p.y-v.y)<o.size+35;});selected=o?.id||null;if(o){remember();time=0;drag={id:o.id,dx:p.x-o.x,dy:p.y-o.y};canvas.setPointerCapture(e.pointerId);}refresh();};canvas.onpointermove=e=>{if(!drag)return;const p=point(e),o=scene.objects.find(o=>o.id===drag.id);o.x=clamp(p.x-drag.dx,0,1200);o.y=clamp(p.y-drag.dy,0,675);draw();};function finishDrag(){if(drag){drag=null;changed();}}canvas.onpointerup=finishDrag;canvas.onpointercancel=finishDrag;
function download(blob,name){const url=URL.createObjectURL(blob),a=document.createElement('a');a.href=url;a.download=name;a.click();setTimeout(()=>URL.revokeObjectURL(url),30000);}
$('save').onclick=()=>{download(new Blob([JSON.stringify(scene,null,2)],{type:'application/json'}),'vault-animation.json');status('Project downloaded. Open project restores this editable scene.');};
function validate(s){if(!s||s.version!==1||typeof s.title!=='string'||s.title.length>90||typeof s.caption!=='string'||s.caption.length>300||!Number.isFinite(s.duration)||s.duration<2||s.duration>60||!Array.isArray(s.objects)||s.objects.length>80)throw Error('Invalid project');s.renderStyle=s.renderStyle==='clinical'?'clinical':'studio';const ids=new Set();for(const o of s.objects){if(!kinds.includes(o.type)||typeof o.id!=='string'||ids.has(o.id)||typeof o.label!=='string'||o.label.length>60||!/^#[0-9a-f]{6}$/i.test(o.color)||!['line','arc'].includes(o.path)||!['smooth','linear'].includes(o.ease)||typeof o.animate!=='boolean')throw Error('Invalid object');ids.add(o.id);for(const k of ['x','y','ex','ey','size','start','end'])if(!Number.isFinite(o[k]))throw Error('Invalid position');if(o.size<15||o.size>180||o.x<0||o.x>1200||o.ex<0||o.ex>1200||o.y<0||o.y>675||o.ey<0||o.ey>675||o.start<0||o.end> s.duration||o.end<=o.start)throw Error('Out-of-range object');}return s;}
$('open').onchange=async e=>{const f=e.target.files[0];if(!f)return;try{if(f.size>1000000)throw Error();const next=validate(JSON.parse(await f.text()));remember();stop();scene=next;time=0;selected=null;changed();status('Project opened.');}catch{status('Could not open this file. Choose a valid Animation Studio JSON project under 1 MB.');}e.target.value='';};
$('png').onclick=()=>{draw(true);canvas.toBlob(b=>{if(b)download(b,'vault-scene.png');draw();});};
$('video').onclick=()=>{if(recording)return;if(!canvas.captureStream||!window.MediaRecorder)return status('Video recording is unavailable in this browser. Use PNG or interactive HTML.');const mime=['video/webm;codecs=vp9','video/webm;codecs=vp8','video/webm'].find(x=>MediaRecorder.isTypeSupported(x));if(!mime)return status('WebM export is unsupported here. Try Chrome or Edge.');stop();time=0;draw(true);let stream,rec;try{stream=canvas.captureStream(30);rec=new MediaRecorder(stream,{mimeType:mime});}catch{stream?.getTracks().forEach(t=>t.stop());return status('Could not start recording. Try interactive HTML instead.');}const chunks=[];recording=true;let start=performance.now();const finish=()=>{recording=false;stream.getTracks().forEach(t=>t.stop());document.querySelectorAll('button,input,select,textarea').forEach(e=>e.disabled=false);refresh();};document.querySelectorAll('button,input,select,textarea').forEach(e=>e.disabled=true);rec.ondataavailable=e=>{if(e.data.size)chunks.push(e.data);};rec.onerror=()=>{finish();status('Video recording failed. Please retry in a foreground tab.');};rec.onstop=()=>{download(new Blob(chunks,{type:'video/webm'}),'vault-animation.webm');finish();status('Silent WebM video downloaded. Keep this tab visible during exports.');};rec.start();status('Recording in real time. Keep this tab visible until download completes.');function frame(now){if(!recording)return;time=Math.min(scene.duration,(now-start)/1000);draw(true);if(time>=scene.duration)rec.stop();else requestAnimationFrame(frame);}requestAnimationFrame(frame);};
$('html').onclick=()=>{const data=JSON.stringify(scene).replace(/</g,'\\u003c');const script=`const scene=${data};const canvas=document.querySelector('canvas'),ctx=canvas.getContext('2d');let time=0,playing=true,selected=null;const clamp=${clamp.toString()};const pos=${pos.toString()};const draw=${draw.toString()};document.querySelector('h1').textContent=scene.title;document.querySelector('p').textContent=scene.caption;document.querySelector('button').onclick=()=>{playing=!playing;document.querySelector('button').textContent=playing?'Pause':'Play';};let last=0;function tick(t){if(playing)time=(time+(last?(t-last)/1000:0))%scene.duration;last=t;draw(true);requestAnimationFrame(tick);}requestAnimationFrame(tick);`;download(new Blob([`<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Vault Animation</title><style>body{font-family:system-ui;background:#f3f6f2;margin:20px;color:#214d40}canvas{width:100%;max-width:1200px}button{padding:12px}</style><h1></h1><canvas width="1200" height="675"></canvas><p></p><button>Pause</button><footer>Schematic teaching illustration · Created with Pharm.D Vault Animation Studio</footer><script>${script}</script></html>`],{type:'text/html'}),'vault-animation.html');status('Standalone interactive HTML downloaded. Open it in a browser or host it to share.');};
try{scene=validate(JSON.parse(localStorage.getItem('vault-animation-v1')));}catch{scene=template('cell');}refresh();function tick(now){if(playing&&!recording){time+=(previous?(now-previous)/1000:0);if(time>=scene.duration){if($('loop').checked)time%=scene.duration;else{time=scene.duration;stop();}}draw();}previous=now;$('scrub').value=time;$('time').textContent=`${time.toFixed(1)} / ${scene.duration} s`;requestAnimationFrame(tick);}requestAnimationFrame(tick);

// Apply edits as they are entered, including mobile and assistive input.
for (const id of ['title','caption','label','color','size']) $(id).oninput=$(id).onchange;
