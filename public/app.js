import {save,load} from './db.js'
import {scan,sampleImage,transcribe} from './vision.js'
import {esc as e,btn as bt,icon as i,vignette} from './ui.js'
import {norm,status,validate,newBatch,verdict,parseSpeech} from './model.js'
const $=s=>document.querySelector(s),app=$('#app'),modal=$('#modal')
let state,b,idx=0,step='',page='home',query='',filter='',busy=false,rec,live,toastTimer,recordTimer,dictation,track,auto=false
const row=()=>b.rows[idx],T=(a,h)=>state.hi?h:a,now=()=>Date.now(),date=t=>new Date(t).toLocaleString('en-IN',{day:'numeric',month:'short',hour:'numeric',minute:'2-digit'})
const labels={'New':'नया','Collecting':'संग्रह','Handover':'हस्तांतरण','Flagged':'जाँच आवश्यक','In review':'समीक्षा में','Ready to send':'भेजने योग्य','Closed':'पूर्ण'}
const badge=v=>`<span class="badge s${Object.keys(labels).indexOf(v)}">${e(T(v,labels[v]))}</span>`
function toast(s){if(modal.open){modal.querySelector('.error')?.remove();modal.insertAdjacentHTML('beforeend','<div class="error" role="alert">'+e(s)+'</div>');return}$('#toast').textContent=s;$('#toast').className='on';clearTimeout(toastTimer);toastTimer=setTimeout(()=>$('#toast').className='',4000)}
function persist(){return save(state).catch(err=>{console.error(err);app.innerHTML='<main><h2>Could not save changes</h2>Close other tabs and check browser storage. Reload before continuing.</main>';throw err})}
function log(text,ms,scope=true){
 b.updated=now();b.events.push({text,time:b.updated,site:scope?row()?.source:'',ms})
 return persist()
}
function seed(){
 let arr=[]
 for(let [k,name] of ['Rampur village','Devgarh school','Kalyanpur ward'].entries()){
 let rows=(k===1?['Main tap','Kitchen tap','Playground tap']:['School tap','Village handpump']).map((source,j)=>({source,b:'B-'+(17+k*10+j),s:'S-'+(101+k*10+j)}))
 let a=newBatch(name,rows,true);a.art=k;a.created=a.updated=now()-(k+1)*3600000
 a.events.push({time:a.created,text:'Illustrative job created • synthetic evidence'})
 a.rows.forEach((r,j)=>{
 if(k===1&&j)return
 r.note=r.source+', bottle '+r.b;r.confirmed=true
 let image=(s,phase)=>({time:a.created,b:r.b,s,photo:sampleImage(r.b,s),phase,example:true})
 r.collection=image(r.s,'collection');r.attempts.push(r.collection)
 if(k===2){r.handover=image(rows[1-j].s,'handover');r.attempts.push(r.handover);r.flag='Pair changed at handover';a.sent=true}
 })
 arr.push(a)
 }
 return arr
}
function popup(title,html){modal.innerHTML=`<div class="line"><h2>${e(title)}</h2>${bt('cancel','','x','square','Close')}</div>${html}`;if(!modal.open)modal.showModal()}
function dismiss(){live?.getTracks().forEach(t=>t.stop());live=null;modal.close();modal.innerHTML=''}
modal.oncancel=ev=>{ev.preventDefault();dismiss()}
function header(){
 let tabs=[['home',T('Field desk','फील्ड डेस्क'),'field'],['lab',T('Lab review','लैब समीक्षा'),'lab'],['insights',T('Insights','आँकड़े'),'stats']]
 return `<header><div class="wrap bar"><button data-do="home" class="brand"><img src="art/drop.svg" alt="">JalSaakshi<sup>AI</sup></button><nav>${tabs.map(([k,t,ic])=>bt(k,t,ic,page===k?'navon':'')).join('')}</nav><div class="tools"><span class="saved">${i('cloud')}${T('On device','इस डिवाइस पर')}</span>${bt('language',T('English','हिन्दी'),'globe','lang') }${bt('settings',state.name.split(/\s+/).slice(0,2).map(s=>s[0]).join('').toUpperCase(),'','avatar','Profile and settings')}</div></div></header>`
}
function desk(){
 return `<section class="hero"><div class="wrap"><div class="eyebrow">${i('calendar',16)}${new Date().toLocaleDateString(state.hi?'hi-IN':'en-GB',{weekday:'long',day:'numeric',month:'long',year:'numeric'})}</div><h1>${T('Field notebook','फ़ील्ड नोटबुक')}</h1><p>${T('Collect water samples and verify each handover.','पानी के नमूने लें और हर हस्तांतरण की जाँच करें।')}</p><div class="buttons">${bt('new',T('New batch','नया बैच'),'plus','primary') }${bt('demo',T('Try a demo','डेमो देखें'),'play','ghost')}</div></div></section>`
}
function list(){
 return `<section class="wrap list"><div class="line section-title"><h2>${T(page==='lab'?'Review queue':'Sample batches',page==='lab'?'समीक्षा सूची':'नमूना बैच')} <small id="total"></small></h2><div class="tools"><label class="search">${i('search',18)}<input id="find" type="search" placeholder="${T('Search batches','खोजें')}" aria-label="Search batches" value="${e(query)}"></label><label class="filter">${i('filter',17)}<select aria-label="Batch status" id="filter"><option value="">${T('All statuses','सभी')}</option>${Object.keys(labels).filter(s=>page!=='lab'||['In review','Closed'].includes(s)).map(s=>`<option value="${s}" ${filter===s?'selected':''}>${T(s,labels[s])}</option>`).join('')}</select>${i('down',15)}</label></div></div><div id="rows"></div></section>`
}
function rows(){
 let items=state.batches.filter(a=>(page!=='lab'||a.sent)&&(!filter||status(a)===filter)&&[a.name,a.code,...a.rows.flatMap(x=>[x.b,x.s,x.source])].join(' ').toLowerCase().includes(query.toLowerCase())).sort((a,b)=>b.updated-a.updated)
 $('#total').textContent=items.length
 $('#rows').innerHTML=`<div class="grid legend"><span>${T('Batch','बैच')}</span><span>${T('Samples','नमूने')}</span><span>${T('Status','स्थिति')}</span><span>${T('Last activity','अपडेट')}</span></div>`+items.map(a=>`<button class="grid entry" data-do="open:${a.id}"><span class="flex">${vignette(a.art)}<span><strong>${e(a.name)}</strong><small>${a.code}${a.demo?' &nbsp; / &nbsp; Demo':''}</small></span></span><span class="count">${i('bottle',18)} ${a.rows.filter(r=>r.collection).length} / ${a.rows.length}</span>${badge(status(a))}<span class="time">${date(a.updated)}</span>${i('right')}</button>`).join('')+(!items.length?`<div class="empty">${query||filter?'No matching batches.':page==='lab'?'Send a batch from the field desk to begin review.':'Create a new batch to start collecting.'}</div>`:'')+`<div class="line under">${bt('help',T('Field guide','गाइड'),'field','plain')}${page==='home'?bt('import','Import job sheet','upload','plain'):bt('receive','Import handover','upload','plain')}</div>`
}
function render(scroll=true){
 if(scroll)window.scrollTo(0,0)
 app.innerHTML=header()+(b?detail():page==='insights'?insights():(page==='home'?desk():`<div class="wrap intro"><h1>${T('Lab review','लैब समीक्षा')}</h1><p>Compare original evidence with handover scans and record a human decision.</p></div>`)+list())
 if($('#rows'))rows()
 if(auto&&b&&step)speak(promptText())
}
function create(example=false,pack){
 const job=pack||{name:example?'Rampur field trial':'',rows:example?[{source:'School tap',b:'B-17',s:'S-101'},{source:'Village handpump',b:'B-18',s:'S-102'}]:[{}]}
 popup(example?'Try a bottle swap':T('New batch','नया बैच'),`<form id="create"><p>${example?'Use prepared images to collect two bottles. At handover, try switching their paper labels. Every test image runs through the local reader.':'Add the expected source, fixed bottle code and paper sample ID from the job sheet.'}</p><label>Batch name<input name="batch" required maxlength="65" placeholder="e.g. Rampur morning route" value="${e(job.name)}"></label><div class="job labels"><span>Source</span><span>Bottle</span><span>Label</span></div><div id="sites">${job.rows.map(site).join('')}</div>${bt('add','Add source','plus','plain')}<footer><button class="primary">${example?'Start demo':T('Create batch','बैच बनायें')} ${i('arrow')}</button></footer></form>`)
 $('#create').onsubmit=ev=>{
 ev.preventDefault()
 try{
 let rows=[...modal.querySelectorAll('.site')].map(el=>{let [source,b,s]=[...el.querySelectorAll('input')].map(x=>x.value.trim());return {source,b:norm(b),s:norm(s)}})
 b=newBatch(ev.target.batch.value,rows,example,pack?'Imported job sheet · Two-code v1':undefined)
 b.code='JS-'+String(++state.seq).padStart(3,'0');b.art=state.seq%4
 state.batches.unshift(b);idx=0;step='source';dismiss();log('Job sheet confirmed by '+state.name,0,false);render()
 }catch(err){toast(err.message)}
 }
}
function site(r={}){return `<div class="job site">${['source','b','s'].map((k,j)=>`<input required maxlength="${j?10:70}" aria-label="${['Source','Bottle','Label'][j]}" placeholder="${['School tap','B-17','S-101'][j]}" value="${e(r[k])}">`).join('')}${bt('remove','','x','square','Remove source')}</div>`}
function detail(){
 let total=b.rows.length,conf=b.rows.filter(r=>r.flag||r.hold).length
 let complete=b.rows.filter(r=>r.handover).length
 let ready=b.rows.every(r=>r.handover||r.hold||r.flag)
 return `<main class="wrap">${bt('back',page==='lab'?'Review queue':'Field notebook','back','plain')}<div class="line title"><div><div class="eyebrow">${b.code} ${b.demo?' / DEMO':''} &nbsp; ${badge(status(b))}</div><h1>${e(b.name)}</h1></div><div class="buttons">${!b.sent?bt('labels','Print labels','print','ghost'):''}${bt('report','View report','file','ghost')}${bt('delete','','trash','square','Delete batch')}</div></div>
 ${step?task():`<section class="paper"><div class="line"><h2>${b.sent?'Handover report':T('Collection log','संग्रह सूची')}</h2><span>${complete} / ${total} rescanned</span></div>
 ${b.decision?`<p class="notice">${e(b.decision)}</p>`:''}
 ${conf?`<p class="warn">${conf} of ${total} samples need attention. Keep original labels intact. A reviewer must resolve the discrepancy.</p>`:''}
 ${b.rows.map((r,j)=>`<div class="line logrow"><div><strong>${e(r.source)}</strong><small>${r.b} &nbsp; / &nbsp; ${r.s} · ${r.hold?'Missing evidence':r.flag?'Conflict':r.handover?'Pair matched':r.collection?'Collected':'Pending'}</small></div><div class="buttons">${bt('proof:'+j,'Evidence','file','plain') }${!b.sent?bt('work:'+j,r.handover||r.flag?'Rescan':r.collection?'Handover':'Collect','arrow','ghost'):''}</div></div>`).join('')}
 <footer>${b.sent?bt('export','Export case','download','ghost')+(page==='lab'&&!b.decision?bt('review','Record decision','lab','primary'):!b.decision?bt('reviewer','Open in Lab review','lab','primary'):''):ready?bt('send','Send for review','lab','primary'):bt('next',T('Continue','जारी रखें'),'arrow','primary')}</footer></section>`}</main>`
}
function next(){
 let j=b.rows.findIndex(r=>!r.collection&&!r.hold&&!r.flag)
 if(j<0)j=b.rows.findIndex(r=>!r.handover&&!r.flag&&!r.hold)
 if(j<0){step='';return render()}
 work(j)
}
function work(j){
 idx=j;let r=row()
 step=r.collection?'handover':r.confirmed?'collection':'source';render()
}
function promptText(){
 let r=row()
 return step==='source'?T('Which source and bottle are you collecting?','पानी कहाँ से लिया? बोतल नंबर बताइए।'):step==='collection'?T('Photograph the bottle code and label together.','बोतल और लेबल के दोनों कोड एक फोटो में लें।'):T('Scan '+r.b+' again at handover.','हस्तांतरण पर '+r.b+' फिर स्कैन करें।')
}
function speak(s){if(!window.speechSynthesis)return toast('Speech playback unavailable. Read the on-screen prompt.');speechSynthesis.cancel();let a=new SpeechSynthesisUtterance(s);a.lang=state.hi?'hi-IN':'en-IN';a.rate=.93;a.onerror=ev=>{if(ev.error!=='interrupted'&&ev.error!=='canceled')toast('Voice unavailable. Use the written prompt.')};speechSynthesis.speak(a)}
function task(){
 let r=row(),source=step==='source',collection=step==='collection',j=source?1:collection?2:3
 return `<div class="work"><aside><div class="eyebrow">Sample ${idx+1} of ${b.rows.length}</div><h2>${e(r.source)}</h2><p>${r.b} &nbsp; / &nbsp; ${r.s}</p>${['Confirm source','Capture both IDs','Verify handover'].map((v,n)=>`<div class="stage ${n+1===j?'current':''}"><span>${n+1<j?i('check',15):n+1}</span>${v}</div>`).join('')}${bt('log','All samples','field','plain')}</aside>
 <section class="paper capture"><div class="line"><div class="eyebrow">${source?'Voice note':collection?'Collection photo':'Handover photo'}</div>${bt('read',auto?'Voice on':'Listen','sound','plain')}</div><h2>${e(promptText())}</h2>
 ${source?`<p>${T('Say the source name and bottle number. You can also type what you observed.','स्रोत और बोतल का नंबर बोलें या नीचे लिखें।')}</p>
 <div class="buttons">${bt('record',T('Record note','रिकॉर्ड करें'),'mic','primary')}${bt('speechfile','Load audio','upload','ghost')}<select id="dialect" aria-label="Speech language"><option value="hindi" ${state.hi?'selected':''}>Hindi / Hinglish</option><option value="english" ${!state.hi?'selected':''}>English</option></select></div>
 <small>Record only with consent. Up to 25 seconds, processed on this device.</small><div id="voice">${r.audio?audio(r.audio):''}</div>
 <label>Field note<textarea id="note" maxlength="500" placeholder="School tap, bottle 17">${e(r.note||'')}</textarea></label>
 ${b.demo?bt('example','Use demo note','play','plain'):''}<div class="buttons">${bt('confirm',T('Read back & confirm','पुष्टि करें'),'check','primary')}${bt('missing','Flag an issue','warning','plain')}</div>`:`<p>Frame one bottle with the fixed B-code and its paper S-label clearly visible. Keep faces out of the photo.</p>
 <div class="target">${i('camera',38)}<div class="buttons">${bt('camera',T('Use camera','कैमरा'),'camera','primary')}${bt('upload',T('Upload photo','फ़ोटो चुनें'),'upload','ghost')}</div></div>
 ${b.demo?`<div class="fixtures"><strong>Demo photos</strong><div class="buttons">${bt('sample','Correct pair','check','ghost')}${bt('swap','Swap label','warning','ghost')}${bt('blur','Blurry photo','camera','ghost')}</div></div>`:''}
 <div class="buttons">${bt('missing','Report missing evidence','warning','plain')}${bt('proof:'+idx,'Review evidence','file','plain')}</div>`}</section></div>`
}

const audio=u=>`<audio controls src="${e(u)}"></audio>`
function picker(accept,fn,capture=false){
 let input=document.createElement('input');input.type='file';input.accept=accept
 if(capture)input.capture='environment'
 input.onchange=async()=>{let f=input.files[0];if(!f)return;if(f.size>45e6)return toast('Choose a file under 45 MB.');try{await fn(f)}catch(err){toast(err.message)}};input.click()
}
const readFile=f=>new Promise((ok,no)=>{let reader=new FileReader();reader.onload=()=>ok(reader.result);reader.onerror=no;reader.readAsDataURL(f)})
async function voiceFile(f){
 if(f.size>6e6)throw Error('Choose a short audio clip under 6 MB.')
 let r=row(),lang=$('#dialect').value
 busy=true
 $('#voice').textContent='Transcribing on device…'
 let start=performance.now()
 try{
 r.audio=await readFile(f);r.note='';$('#note').value=''
 await log('Voice clip attached with consent')
 let t=await transcribe(f,lang)
 r.transcript=r.note=t.slice(0,500)
 await log('Local transcript · '+r.note,Math.round(performance.now()-start))
 if(!t)toast('Unclear audio. Repeat or type your observation.')
 }catch(err){console.error(err);await log('Transcription incomplete. Manual confirmation required.');toast('Could not transcribe. Type a note or record again.')}
 finally{busy=false;render(false);if(auto&&r.note)confirmSource()}
}
function stopRecording(){clearTimeout(recordTimer);if(rec?.state==='recording')rec.stop();track?.getTracks().forEach(t=>t.stop());rec=null}
async function mic(){
 dismiss();busy=true
 try{
 track=await navigator.mediaDevices.getUserMedia({audio:{noiseSuppression:true,echoCancellation:true}})
 let chunks=[];rec=new MediaRecorder(track);let mime=rec.mimeType
 rec.ondataavailable=ev=>chunks.push(ev.data)
 rec.onstop=()=>voiceFile(new Blob(chunks,{type:mime}))
 rec.start();recordTimer=setTimeout(stopRecording,25000)
 $('[data-do="record"]').innerHTML=i('stop')+' Stop recording';$('[data-do="record"]').classList.add('danger')
 }catch(err){stopRecording();busy=false;toast('Microphone unavailable. Allow access, load a clip or type your note.')}
}
function confirmSource(){
 const r=row(),text=$('#note').value.trim()
 if(!text)return toast('Record or type a source observation first.')
 r.note=text
 const s=parseSpeech(text),other=s.sources.some(v=>!r.source.toLowerCase().replace(/[ -]/g,'').includes(v))
 let alert=s.safety?T('I can’t certify water safety or approve samples. I can refer the question to the lab.','मैं पानी की सुरक्षा तय नहीं कर सकती। लैब से जाँच कराएँ।'):s.bottle&&s.bottle!==r.b?'You said '+s.bottle+'. The task lists '+r.b+'.':other?'The spoken source differs from the job sheet.':''
 speak(alert||T('I heard '+text+'. Does this match '+r.source+' and '+r.b+'?','आपने कहा '+text+'। '+r.source+' और '+r.b+' सही है?'))
 log('Readback · '+text+(alert?' · '+alert:''))
 popup(alert?'Check this note':'Confirm the source',`<p>${e(text)}</p><strong>Job sheet · ${e(r.source)} / ${r.b}</strong><p class="${alert?'warn':'notice'}">${e(alert||'Confirm only if the observation and both job details agree.')}</p><footer>${bt('cancel','Correct note','','ghost')}${alert?bt('missing','Refer to lab','lab','primary'):bt('accept','Matches job sheet','check','primary')}</footer>`)
}
async function camera(){
 popup('Photograph both codes',`<video autoplay muted playsinline></video><footer>${bt('snap','Take photo','camera','primary')}</footer>`)
 try{let stream=await navigator.mediaDevices.getUserMedia({video:{facingMode:{ideal:'environment'},width:{ideal:1920}}})
 if(!$('video'))return stream.getTracks().forEach(t=>t.stop())
 live=stream;$('video').srcObject=live
 }catch{dismiss();picker('image/*',async f=>inspect(await readFile(f)),true)}
}
function photoLabel(a){return a.error||[a.b,a.s].join(' / ')}
async function inspect(src,example=false){
 const r=row(),phase=step
 busy=true;const start=performance.now()
 popup('Reading both IDs',`<p>Checking sharpness and reading the printed codes locally…</p>`)
 try{
 const a={...await scan(src),time:now(),phase,example,ms:Math.round(performance.now()-start)}
 if(!example&&phase==='handover'&&a.photo===r.collection?.photo)a.error='Same image as collection. Take a fresh handover photo.'
 const result=verdict(r,a)
 a.result=result;r.attempts.push(a)
 if(result==='conflict'){
 r.flag='Expected '+r.b+' / '+r.s+', saw '+a.b+' / '+a.s
 if(phase==='handover')r.handover=a
 for(let x of b.rows)if(x!==r&&(x.s===a.s||x.b===a.b))x.linked='An ID also appeared in the scan for '+r.b
 }
 await log(phase+' scan · '+photoLabel(a)+' · '+result,a.ms)
 let msg=a.error||r.flag||'Confirm the printed codes against the photo.'
 if(result==='conflict')msg=T(r.flag+'. Keep both labels unchanged. Refer to the lab.',r.b+' पर '+a.s+' है। रिकॉर्ड में '+r.s+' था। लैब को दिखाएँ।')
 if(auto||result!=='match')speak(msg)
 popup(result==='conflict'?'Label mismatch':a.error?'Retake needed':'Check the reading',`<div class="scan"><img src="${a.photo}" alt="Bottle scan"><div><small>${example?'DEMO PHOTO':'ON-DEVICE OCR'}</small><h3>${a.error?'Unreadable':photoLabel(a)}</h3><p class="${result==='match'?'notice':'warn'}">${e(msg)}</p><small>${a.b?'OCR score '+a.confidence+'/100 · ':''}${a.ms} ms</small></div></div><footer>${bt('retake','Retake','camera','ghost')}${result==='match'?bt('acceptphoto','Confirm scan','check','primary'):a.error?bt('missing','Flag as missing','warning','primary'):bt('flag','Keep for review','lab','primary')}</footer>`)
 }catch(err){console.error(err);dismiss();toast('Unable to read image. Try a JPG or PNG.')}
 finally{busy=false}
}

function evidence(r){
 return `<article><h3>${e(r.source)} · ${r.b} / ${r.s}</h3><p>${e(r.note||'No field note')} ${r.confirmed?'(confirmed)':'(unconfirmed)'}</p>${r.audio?audio(r.audio):''}
 ${[r.flag,r.linked,r.hold].filter(Boolean).map(s=>`<p class="warn">${e(s)}</p>`).join('')}
 <div class="photos">${r.attempts.map((a,n)=>`<figure><img src="${e(a.photo)}" alt="Capture ${n+1}"><figcaption>${e(a.phase)} · ${date(a.time)}<br>${e(photoLabel(a))}<br>${e(a.result||verdict(r,a))} ${a.confidence!=null?'· OCR '+e(a.confidence)+'/100':''} ${a.example?'· Demo':''} ${[r.handover?.time,r.collection?.time].includes(a.time)?'· On record':''}</figcaption></figure>`).join('')||'No photographs'}</div></article>`
}
function report(){
 popup('Sample handover report',`<p>${b.code} · ${e(b.name)} · ${b.demo?'DEMONSTRATION · ':''}${status(b)}</p>
 <strong>${b.rows.filter(r=>r.handover).length} of ${b.rows.length} rescanned · ${b.rows.filter(r=>r.flag).length} conflicts · ${b.rows.filter(r=>r.hold).length} missing</strong>
 <p>${e(b.protocol)}. Compare each fixed B-code and S-label with the job sheet and confirmed collection. Missing or conflicting evidence requires lab review. OCR scores refer only to text recognition.</p>
 ${b.decision?`<p class="notice">${e(b.decision)}</p>`:''}
 ${b.rows.map(evidence).join('')}<h3>Activity log</h3>${b.events.map(x=>`<div class="event"><small>${date(x.time)} · ${e(x.site)}</small>${e(x.text)}</div>`).join('')}
 <p>Evidence record only. This report cannot establish water safety or sample origin.</p><footer>${bt('print','Print / Save PDF','print','primary')}</footer>`)
}
function download(obj,name){
 const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(obj,null,2)],{type:'application/json'}));a.download=name+'.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000)
}
function receive(data){
 if(!data?.sent||!Array.isArray(data.events)||typeof data.name!=='string'||data.decision)throw Error('Select an undecided exported case.')
 validate(data.rows)
 for(let r of data.rows){
 if(!Array.isArray(r.attempts)||r.attempts.some(a=>!/^data:image\/jpeg;base64,[a-z0-9+/=]+$/i.test(a.photo))||(r.audio&&!/^data:audio\/[a-z0-9.+;-]+(?:=[\w.-]+)?;base64,[a-z0-9+/=]+$/i.test(r.audio)))throw Error('Invalid media in case.')
 if(!r.hold&&(!r.collection||!r.handover||!r.confirmed||!['collection','handover'].every(phase=>r.attempts.some(a=>a.phase===phase&&a.time===r[phase].time&&verdict(r,a)==='match'))))r.hold='Incomplete imported evidence'
 if(r.attempts.some(a=>verdict(r,a)==='conflict'))r.flag='Mismatch in imported scans'
 }
 if(!data.events.every(x=>x&&Number.isFinite(x.time)))throw Error('Invalid activity log.')
 b={...data,id:crypto.randomUUID(),updated:now(),code:'JS-'+String(++state.seq).padStart(3,'0'),art:0}
 state.batches.unshift(b);log('Imported copy. Check original evidence and sender before relying on this case.',0,false);step='';render()
}
function insights(){
 const all=state.batches.filter(a=>!a.demo),rs=all.flatMap(a=>a.rows),scans=rs.flatMap(r=>r.attempts)
 let ms=all.flatMap(a=>a.events.filter(x=>x.text.startsWith('Local transcript')).map(x=>x.ms)).filter(Number.isFinite)
 let quant=(a,p)=>a.length?Math.round([...a].sort((a,b)=>a-b)[Math.ceil(a.length*p)-1])+' ms':'—'
 let times=scans.map(s=>s.ms).filter(Number.isFinite)
 return `<main class="wrap"><h1>Insights</h1><p>On this device · Demo batches excluded</p><section class="paper"><h2>Field performance</h2>${[['Batches',all.length],['Samples with a confirmed collection',rs.filter(r=>r.collection).length+' / '+rs.length],['Pairing conflicts',rs.filter(r=>r.flag).length],['Unreadable images',scans.filter(a=>a.error).length],['Lab decisions',all.filter(a=>a.decision).length],['Image check · median / p95',quant(times,.5)+' / '+quant(times,.95)],['Speech processing · median / p95',quant(ms,.5)+' / '+quant(ms,.95)],['Metered AI charges','₹0 · local models']].map(([k,v])=>`<div class="line logrow"><span>${k}</span><strong>${v}</strong></div>`).join('')}<p>Times include local model startup. Device, storage and labour costs are excluded. Counts reflect observations, not independently verified accuracy.</p>${bt('metrics','Export measurements','download','ghost')}</section></main>`
}
function settings(){
 popup('Field settings',`<form id="profile"><label>Display initials or alias<input required name="name" maxlength="32" value="${e(state.name)}"></label><p>Field and lab views share this browser profile. Local encryption protects stored records, but anyone using this profile can open both views.</p><p id="offline">Checking offline files…</p><footer>${bt('cleardemo','Remove demos','trash','plain')}<button class="primary">Save settings</button></footer></form>`)
 navigator.serviceWorker?.getRegistration().then(r=>{if($('#offline'))$('#offline').textContent=r?.active?'Offline files available on this device.':'Keep the app open while offline files download.'})
 $('#profile').onsubmit=ev=>{ev.preventDefault();state.name=ev.target.elements.name.value.trim()||'MS';persist();dismiss();render(false)}
}
function help(){
 popup('Field guide',`<h3>1. Prepare</h3><p>Start a demo with synthetic photos, or create a batch from a job sheet. Give each bottle a permanent B-code and a separate S-label. Print the test labels from the batch log.</p><h3>2. Collect</h3><p>Confirm the source aloud. Hold both IDs upright in one frame, with dark text on white paper. Verify the reading before continuing.</p><h3>3. Hand over</h3><p>Rescan the same bottles. If a pairing changes, keep both labels in place and send the records to the lab. All attempts stay in the report.</p><h3>4. Review</h3><p>Use Lab review on this device or transfer an exported case privately. Record the human decision and print the report. The app cannot determine water quality.</p>${bt('template','Download example job sheet','download','ghost') }`)
}
function ask(title,text,act,label){popup(title,`<p>${e(text)}</p><footer>${bt('cancel','Cancel','','ghost')}${bt(act,label,'','primary')}</footer>`)}


document.oninput=ev=>{
 const v=ev.target.value
 if(ev.target.id==='find'){query=v;rows()}
 if(ev.target.id==='filter'){filter=v;rows()}
 if(ev.target.id==='note'){row().note=v;persist()}
}
function go(dest){b=null;step='';query=filter='';page=dest;dismiss();render()}
document.onclick=async ev=>{
 const el=ev.target.closest('[data-do]');if(!el)return
 const [act,arg]=el.dataset.do.split(':')
 if(busy){if(act==='record'&&rec)return stopRecording();return toast('Finishing local processing…')}
 const r=b&&row()
 try{switch(act){
 case 'home':case 'lab':case 'insights':return go(act)
 case 'back':return go(page)
 case 'cancel':case 'retake':return dismiss()
 case 'settings':return settings()
 case 'language':state.hi=!state.hi;persist();return render(false)
 case 'cleardemo':return ask('Delete demo batches?','This removes every demo and any evidence you added to a demo. Real batches stay on this device.','erase','Remove demos')
 case 'erase':state.batches=state.batches.filter(a=>!a.demo);persist();return go('home')
 case 'help':return help()
 case 'new':return create()
 case 'demo':return create(true)
 case 'template':return download({name:'Water collection route',rows:[{source:'School tap',b:'B-17',s:'S-101'},{source:'Village handpump',b:'B-18',s:'S-102'}]},'job-sheet')
 case 'import':case 'receive':return picker('.json',async f=>{let data=JSON.parse(await f.text());if(act==='receive')return receive(data);validate(data.rows);create(false,data)})
 case 'metrics':return download(state.batches.filter(x=>!x.demo).map(x=>({batch:x.code,status:status(x),samples:x.rows.map(r=>({conflict:!!r.flag,missing:!!r.hold,scans:r.attempts.map(a=>({ms:a.ms,result:a.result}))})),transcription_ms:x.events.filter(a=>a.text.startsWith('Local transcript')).map(a=>a.ms)})),'jal-measurements')
 case 'add':if($('#sites').children.length<12)$('#sites').insertAdjacentHTML('beforeend',site());else toast('12 samples per batch');break
 case 'remove':if($('#sites').children.length>1)el.closest('.site').remove();break
 case 'open':b=state.batches.find(x=>x.id===arg);idx=0;step='';return render()
 case 'delete':return ask('Delete batch?','This permanently removes this batch and all its evidence from this browser.','destroy','Delete')
 case 'destroy':state.batches=state.batches.filter(a=>a!==b);persist();return go(page)
 case 'labels':return popup('Test labels',`<p>Attach the fixed B-code above the removable S-label. Use only on demonstration bottles.</p>${b.rows.map(x=>`<div class="slip"><b>${x.b}</b><b>${x.s}</b></div>`).join('')}<footer>${bt('print','Print labels','print','primary')}</footer>`)
 case 'print':return window.print()
 case 'report':return report()
 case 'log':step='';return render()
 case 'work':return work(+arg)
 case 'next':return next()
 case 'proof':return popup('Evidence log',evidence(b.rows[+arg]))
 case 'read':auto=!auto;if(!auto)window.speechSynthesis?.cancel();return render(false)
 case 'record':case 'speechfile':return ask('Voice consent','Include only a short clip with the speaker’s permission. Avoid personal details. The clip stays on this device unless you export it.',act==='record'?'startmic':'loadclip',act==='record'?'Consent & record':'Consent & load')
 case 'loadclip':dismiss();return picker('audio/*',voiceFile)
 case 'startmic':return mic()
 case 'example':r.note=$('#note').value=r.source+', bottle '+r.b.slice(2);return persist()
 case 'confirm':return confirmSource()
 case 'accept':dismiss();r.confirmed=true;log('Collector confirmed '+r.source+' / '+r.b);step='collection';return render()
 case 'upload':return picker('image/*',async f=>inspect(await readFile(f)))
 case 'camera':return camera()
 case 'snap':{
 const v=$('video'),c=document.createElement('canvas');if(!v.videoWidth)return toast('Camera starting…')
 c.width=v.videoWidth;c.height=v.videoHeight;c.getContext('2d').drawImage(v,0,0);dismiss();return inspect(c.toDataURL('image/jpeg',.95))}
 case 'sample':case 'swap':case 'blur':if(b.demo)return inspect(sampleImage(r.b,act==='swap'?(b.rows.find(y=>y!==r)?.s||'S-902'):r.s,act==='blur'),true);break
 case 'acceptphoto':{
 let a=r.attempts.at(-1)
 if(verdict(r,a)!=='match')return
 dismiss();r[step]=a;log('Confirmed '+step+' photo '+r.b+' / '+r.s)
 toast(step==='collection'?'Collection saved':'Handover scan saved');return next()}
 case 'flag':dismiss();log('Collector retained conflict for lab review');return next()
 case 'missing':return popup('Refer to the lab',`<label>What needs review?<textarea maxlength="350" id="reason" placeholder="e.g. Label damaged or source uncertain"></textarea></label><footer>${bt('refer','Save for review','warning','primary')}</footer>`)
 case 'refer':if(!$('#reason').value.trim())return toast('Describe the issue.');r.hold=$('#reason').value.trim();dismiss();log('Referral · '+r.hold);return next()
 case 'send':return ask('Send for lab review?','Lock this batch and place it in Lab review on this device. Nothing is sent over the internet.','submit','Send for review')
 case 'submit':dismiss();b.sent=true;log('Locked for lab review by '+state.name,0,false);render();return toast('Added to Lab review')
 case 'reviewer':page='lab';return render()
 case 'export':return ask('Export evidence?','The JSON file contains unencrypted voice notes and photos. Share it only with an authorised reviewer.','savefile','Export case')
 case 'savefile':dismiss();return download(b,b.code+'-handover')
 case 'review':return popup('Reviewer decision',`<label>Reviewer alias<input id="reviewer" maxlength="40"></label><label>Disposition<select id="outcome"><option>Request recollection</option><option>Escalate to supervisor</option>${b.rows.every(r=>!r.flag&&!r.hold&&!r.linked&&r.handover)?'<option>Accept documentation</option>':''}</select></label><label>Reason<textarea id="why" maxlength="400"></textarea></label><p>Documentation review only. This does not certify the water.</p><footer>${bt('decide','Sign review','check','primary')}</footer>`)
 case 'decide':if(!$('#why').value.trim()||!$('#reviewer').value.trim())return toast('Add a reviewer and reason.');b.decision=$('#outcome').value+' · '+$('#reviewer').value+' · '+$('#why').value;log(b.decision,0,false);dismiss();return render()
 }}catch(err){toast(err.message);console.error(err)}
}
try{
 state=await load()
 if(!state){state={name:'Meena Sharma',seq:3,batches:seed()};state.batches.forEach((a,j)=>a.code='JS-00'+(3-j));await persist()}
 render()
 if('serviceWorker' in navigator)navigator.serviceWorker.register('/sw.js').catch(console.error)
}catch(err){app.textContent='JalSaakshi needs a secure local browser with device storage. '+err.message;console.error(err)}

