let db,key,chain=Promise.resolve(),version=0
function op(mode,fn){
 return new Promise((ok,no)=>{
 const t=db.transaction('book',mode),q=fn(t.objectStore('book'))
 t.oncomplete=()=>ok(q.result)
 t.onabort=()=>no(t.error||Error('Another tab saved changes. Reload before editing.'))
 })
}
export async function load(){
 let req=indexedDB.open('jalsaakshi-field',1)
 req.onupgradeneeded=()=>req.result.createObjectStore('book')
 db=await new Promise((ok,no)=>{req.onsuccess=()=>ok(req.result);req.onerror=()=>no(req.error)})
 let read=id=>op('readonly',s=>s.get(id))
 key=await read('key')
 if(!key){key=await crypto.subtle.generateKey({name:'AES-GCM',length:256},false,['encrypt','decrypt']);await op('readwrite',s=>s.add(key,'key'))}
 let data=await read('data')
 if(!data)return null
 version=data.version
 let raw=await crypto.subtle.decrypt({name:'AES-GCM',iv:data.iv},key,data.cipher)
 return JSON.parse(new TextDecoder().decode(raw))
}
export function save(state){
 let raw=new TextEncoder().encode(JSON.stringify(state))
 chain=chain.then(async()=>{
 const iv=crypto.getRandomValues(new Uint8Array(12))
 const cipher=await crypto.subtle.encrypt({name:'AES-GCM',iv},key,raw)
 await op('readwrite',s=>{let r=s.get('data');r.onsuccess=()=>{
 if((r.result?.version||0)!==version)return s.transaction.abort()
 s.put({cipher,iv,version:version+1},'data')};return r})
 version++
 })
 return chain
}
