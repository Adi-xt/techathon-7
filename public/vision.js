let worker,voice
const canvas=(w,h)=>Object.assign(document.createElement('canvas'),{width:w,height:h})
export async function transcribe(blob,lang){
 const raw=await blob.arrayBuffer(),ctx=new AudioContext()
 let audio
 try{audio=await ctx.decodeAudioData(raw)}finally{await ctx.close()}
 const rate=16000, off=new OfflineAudioContext(1,Math.ceil(rate*Math.min(audio.duration,25)),rate)
 const source=off.createBufferSource();source.buffer=audio;source.connect(off.destination);source.start()
 const wave=(await off.startRendering()).getChannelData(0)
 if(!wave.some(v=>Math.abs(v)>.008))throw Error('No speech detected')
 if(lang==='hindi'){try{return await Promise.race([hindiNote(wave),new Promise((_,no)=>setTimeout(()=>no(Error('timeout')),30000))])}catch(err){console.error(err);hindi=null}}
 voice ||= new Worker('/speech-worker.js',{type:'module'})
 return new Promise((resolve,reject)=>{
 let t=setTimeout(()=>{voice.terminate();voice=null;reject(Error('Timed out'))},90000)
 voice.onmessage=e=>{clearTimeout(t);e.data.error?reject(Error(e.data.error)):resolve(e.data.text)}
 voice.onerror=e=>{clearTimeout(t);voice=null;reject(Error(e.message))}
 voice.postMessage({wave,lang})
 })
}
export function sampleImage(b,s,blur=false){
 let c=canvas(720,720),g=c.getContext('2d')
 g.fillStyle='#dceae2';g.fillRect(0,0,720,720)
 g.fillStyle='#0f5d57';g.beginPath();g.roundRect(222,22,276,120,15);g.fill()
 g.fillStyle='#a4d7cc';g.beginPath();g.roundRect(106,111,508,594,80);g.fill()
 g.fillStyle='#f2f9f5';g.fillRect(124,209,472,173)
 g.fillStyle='#fff';g.fillRect(124,413,472,180)
 g.font='bold 113px Arial';g.textAlign='center';g.fillStyle='#142729'
 g.fillText(b,360,337);g.fillText(s,360,546)
 if(!blur)return c.toDataURL('image/jpeg',.94)
 let d=canvas(720,720),k=d.getContext('2d');k.filter='blur(18px)';k.drawImage(c,0,0);return d.toDataURL('image/jpeg')
}
export async function scan(src){
 const img=new Image();img.src=src;await img.decode()
 let f=Math.min(1,1600/Math.max(img.width,img.height)),w=Math.round(img.width*f),h=Math.round(img.height*f)
 const c=canvas(w,h),g=c.getContext('2d',{willReadFrequently:true})
 g.drawImage(img,0,0,w,h)
 const photo=c.toDataURL('image/jpeg',.87)
 const pix=g.getImageData(0,0,w,h).data
 let sum=0,n=0
 for(let y=3;y<h-3;y+=2)for(let x=3;x<w-3;x+=2){
 let i=4*(y*w+x)+1
 let d=4*pix[i]-pix[i-4]-pix[i+4]-pix[i-w*4]-pix[i+w*4];sum+=d*d;n++
 }
 let sharp=Math.round(sum/Math.max(1,n))
 if(sharp<20||Math.min(w,h)<120)return {photo,sharp,error:'Image too soft or too small. Hold steady, focus on both IDs and retake.'}
 try{
 worker ||= Tesseract.createWorker('eng',1,{workerPath:location.origin+'/ocr/worker.min.js',corePath:location.origin+'/ocr/tesseract-core-lstm.js',langPath:location.origin+'/ocr',gzip:false,workerBlobURL:false,cacheMethod:'none'})
 const reader=await worker
 let reads=[],b='',s='',confidence=0
 for(let mode of ['11','6']){
 await reader.setParameters({tessedit_pageseg_mode:mode,tessedit_char_whitelist:'BS-0123456789'})
 const {data}=await reader.recognize(c)
 reads.push(data.text);confidence=Math.max(confidence,data.confidence)
 let str=data.text.replace(/[ \t]/g,'')
 let ids=[...str.matchAll(/([BS])-?(\d{1,8})(?!\d)/g)]
 let pick=t=>[...new Set(ids.filter(i=>i[1]===t).map(i=>t+'-'+i[2]))]
 let bs=pick('B'),ss=pick('S')
 if(bs.length>1||ss.length>1)return {photo,sharp,error:'Multiple IDs in view. Photograph just one bottle.'}
 if(bs.length===1&&ss.length===1){b=bs[0];s=ss[0];break}
 }
 return {photo,sharp,b,s,confidence,read:reads.join(' / ').slice(0,140),error:!b||!s?'Could not read both codes. Fill the frame with B- and S- labels.':''}
 }catch(e){worker=null;console.error(e);return {photo,sharp,error:'Local label reader unavailable. Try again or refer the missing evidence.'}}
}
let hindi
async function hindiNote(wave){
 if(!hindi)hindi=(async()=>{
 await import('/speech/vosk.js')
 return window.Vosk.createModel(location.origin+'/speech/hi.tar.gz',-1)
 })()
 let model=await hindi
 return new Promise((ok,no)=>{
 const r=new model.KaldiRecognizer(16000)
 let timer,parts=[]
 const done=()=>{r.remove();clearTimeout(timer);ok(parts.join(' ').trim())}
 r.on('result',m=>{parts.push(m.result.text);clearTimeout(timer);timer=setTimeout(done,280)})
 r.on('error',()=>{clearTimeout(timer);r.remove();no(Error('Hindi transcription failed'))})
 timer=setTimeout(()=>{r.remove();no(Error('Timed out'))},30000)
 r.acceptWaveformFloat(wave,16000);r.retrieveFinalResult()
 })
}
