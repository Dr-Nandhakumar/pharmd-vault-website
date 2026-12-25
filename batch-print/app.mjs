import * as pdfjs from './pdf.min.mjs';
pdfjs.GlobalWorkerOptions.workerSrc=new URL('./pdf.worker.min.mjs',import.meta.url).href;
const $=id=>document.getElementById(id),{PDFDocument}=globalThis.PDFLib;
let docs=[],busy=false,seq=0,urls=[],installEvent=null;
function say(text,error=false){$('status').textContent=text;$('status').classList.toggle('error',error)}
function format(bytes){return bytes<1048576?(bytes/1024).toFixed(0)+' KB':(bytes/1048576).toFixed(1)+' MB'}
function selected(){return docs.filter(d=>d.checked&&d.pages>0&&!d.error)}
function render(){
 $('list').replaceChildren();
 if(!docs.length){let e=document.createElement('li');e.className='empty';e.textContent='No files added yet.';$('list').append(e)}
 docs.forEach((d,i)=>{let el=document.createElement('li');el.className='entry';
 const cb=document.createElement('input');cb.type='checkbox';cb.checked=d.checked;cb.disabled=busy||!!d.error;cb.setAttribute('aria-label','Select '+d.file.name);cb.onchange=()=>{d.checked=cb.checked;render()};
 const meta=document.createElement('div');meta.className='meta';let name=document.createElement('div');name.className='name';name.textContent=(i+1)+'. '+d.file.name;
 let detail=document.createElement('div');detail.className='details';detail.textContent=d.error||d.pages+' page'+(d.pages===1?'':'s')+' · '+format(d.file.size);meta.append(name,detail);
 const actions=document.createElement('div');actions.className='actions';
 for(const [label,alt,fn,disabled] of [['↑','Move up',()=>{[docs[i-1],docs[i]]=[docs[i],docs[i-1]]},i===0],['↓','Move down',()=>{[docs[i+1],docs[i]]=[docs[i],docs[i+1]]},i===docs.length-1],['×','Remove',()=>{docs.splice(i,1)},false]]){let b=document.createElement('button');b.textContent=label;b.setAttribute('aria-label',alt+' '+d.file.name);b.disabled=busy||disabled;b.onclick=()=>{fn();render()};actions.append(b)}el.append(cb,meta,actions);$('list').append(el)});
 const s=selected();$('summary').textContent=s.length+' selected · '+s.reduce((n,d)=>n+d.pages,0)+' pages';
 $('print').disabled=busy||!s.length;$('save').disabled=busy||!s.length;
 for(const id of ['add','all','none','sort','clear','paper'])$(id).disabled=busy;
}
async function add(files){if(busy)return;busy=true;render();say('Reading PDFs…');let skipped=0;for(const file of files){if(!file.name.toLowerCase().endsWith('.pdf')&&file.type!=='application/pdf'){skipped++;continue}if(docs.some(d=>d.file.name===file.name&&d.file.size===file.size&&d.file.lastModified===file.lastModified)){skipped++;continue}let d={id:++seq,file,checked:false,pages:0,error:''};try{if(file.size>100*1024*1024)throw Error('File exceeds 100 MB');const pdf=await PDFDocument.load(await file.arrayBuffer());if(pdf.isEncrypted)throw Error('Protected PDF not supported');d.pages=pdf.getPageCount();if(!d.pages)throw Error('No pages');d.checked=true}catch(e){d.error='Cannot read: '+(String(e.message||e).includes('encrypted')?'password-protected PDF':String(e.message||e).slice(0,95))}docs.push(d)}busy=false;render();say(skipped?skipped+' duplicate or non-PDF file(s) skipped.':'Ready. Arrange and select files to print.',false)}
async function merge(items){const out=await PDFDocument.create();for(const item of items){const pdf=await PDFDocument.load(await item.file.arrayBuffer());if(pdf.isEncrypted)throw Error('Protected PDF: '+item.file.name);const pages=await out.copyPages(pdf,pdf.getPageIndices());for(const p of pages)out.addPage(p)}return out.save()}
function clearPrint(){for(const u of urls)URL.revokeObjectURL(u);urls=[];$('printPages').replaceChildren()}
function download(bytes){const blob=new Blob([bytes],{type:'application/pdf'});const u=URL.createObjectURL(blob);const a=document.createElement('a');a.href=u;a.download='BatchPrint-'+new Date().toISOString().slice(0,10)+'.pdf';document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(u),60000)}
function imageBlob(canvas){return new Promise((res,rej)=>canvas.toBlob(b=>b?res(b):rej(Error('Page preview failed')),'image/png'))}
async function doBatch(print){if(busy||!selected().length)return;const s=selected();const size=s.reduce((n,d)=>n+d.file.size,0);if(size>180*1024*1024){say('Batch exceeds 180 MB. Select fewer files.',true);return}busy=true;render();clearPrint();let bytes;try{say('Combining '+s.length+' PDF files…');bytes=await merge(s);if(!print){download(bytes);say('Merged PDF saved.');return}
 const paper=$('paper').value;const page=paper==='a4l'?['A4 landscape','190mm']:paper==='letter'?['letter portrait','259mm']:['A4 portrait','277mm'];$('pageStyle').textContent='@page {size:'+page[0]+'; margin:10mm;}';document.documentElement.style.setProperty('--print-height',page[1]);
 const pdf=await pdfjs.getDocument({data:bytes.slice(),isEvalSupported:false,useSystemFonts:true,disableFontFace:true}).promise;
 if(pdf.numPages>200){await pdf.destroy();download(bytes);say('More than 200 pages: merged PDF saved. Open and print it in your PDF viewer.',true);return}
 try{for(let i=1;i<=pdf.numPages;i++){say('Preparing print page '+i+' of '+pdf.numPages+'…');let page=await pdf.getPage(i);let viewport=page.getViewport({scale:2});const cap=2200/Math.max(viewport.width,viewport.height);if(cap<1)viewport=page.getViewport({scale:2*cap});const canvas=document.createElement('canvas');canvas.width=Math.ceil(viewport.width);canvas.height=Math.ceil(viewport.height);const ctx=canvas.getContext('2d');await page.render({canvasContext:ctx,viewport,background:'white'}).promise;
 let u=URL.createObjectURL(await imageBlob(canvas));urls.push(u);const img=new Image();img.src=u;img.alt='Page '+i;await img.decode();let section=document.createElement('section');section.append(img);$('printPages').append(section);canvas.width=1;canvas.height=1;page.cleanup()}
 }finally{await pdf.destroy()}
 say('Ready to print '+s.length+' files in one job. Choose printer in the print dialog. If no dialog appears, use Save merged PDF.');
 window.print();
 }catch(e){clearPrint();say('Could not complete '+(print?'print preparation':'merge')+'. '+String(e.message||e).slice(0,180)+(bytes?' Use Save merged PDF and print with your PDF viewer.':''),true)}finally{busy=false;render()}}
 $('add').onclick=()=>$('files').click();$('files').onchange=()=>{let f=[...$('files').files];$('files').value='';add(f)};
 for(const ev of ['dragover','dragenter'])$('drop').addEventListener(ev,e=>{e.preventDefault();$('drop').classList.add('over')});
 $('drop').addEventListener('dragleave',()=> $('drop').classList.remove('over'));$('drop').addEventListener('drop',e=>{e.preventDefault();$('drop').classList.remove('over');add([...e.dataTransfer.files])});
 $('all').onclick=()=>{docs.forEach(d=>d.checked=!d.error);render()};$('none').onclick=()=>{docs.forEach(d=>d.checked=false);render()};$('sort').onclick=()=>{docs.sort((a,b)=>a.file.name.localeCompare(b.file.name,undefined,{numeric:true,sensitivity:'base'}));render()};$('clear').onclick=()=>{docs=[];clearPrint();render();say('List cleared.')};$('save').onclick=()=>doBatch(false);$('print').onclick=()=>doBatch(true);window.addEventListener('afterprint',clearPrint);
 window.addEventListener('beforeinstallprompt',e=>{e.preventDefault();installEvent=e;$('install').hidden=false});$('install').onclick=async()=>{if(installEvent){await installEvent.prompt();installEvent=null;$('install').hidden=true}};if('serviceWorker' in navigator){navigator.serviceWorker.register('./sw.js').then(()=>navigator.serviceWorker.ready).then(()=>$('offline').textContent='Offline cache ready · no uploads').catch(()=>{})}render();
