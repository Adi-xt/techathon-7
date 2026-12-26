export const norm=v=>String(v).trim().toUpperCase().replace(/^([BS])[ -]?(\d+)$/,'$1-$2')
export const status=b=>b.decision?'Closed':b.sent?'In review':b.rows.some(x=>x.hold||x.flag)?'Flagged':b.rows.every(x=>x.handover)?'Ready to send':b.rows.every(x=>x.collection)?'Handover':b.rows.some(x=>x.collection||x.confirmed||x.attempts.length)?'Collecting':'New'
export function validate(rows){
 if(!Array.isArray(rows)||!rows.length||rows.length>12)throw Error('Use 1–12 samples per batch.')
 for(let r of rows){
 if(!r||typeof r.source!=='string'||!r.source.trim()||r.source.length>70)throw Error('Enter a source for every sample.')
 if(!/^B-\d{1,8}$/.test(r.b)||!/^S-\d{1,8}$/.test(r.s))throw Error('Use printed IDs like B-17 and S-101.')
 }
 for(let k of ['b','s'])if(new Set(rows.map(r=>r[k])).size!==rows.length)throw Error('Duplicate IDs. Give each bottle and label a unique code.')
}
export function newBatch(name,rows,demo=false,protocol='Two-code handover v1'){
 validate(rows)
 if(typeof name!=='string'||!name.trim()||name.length>65)throw Error('Give the batch a name (1–65 characters).')
 return {id:crypto.randomUUID(),name:name.trim(),protocol,rows:rows.map(({source,b,s})=>({source,b,s,attempts:[]})),demo,created:Date.now(),updated:Date.now(),events:[]}
}
export function verdict(row,scan){
 if(scan.error||!scan.b||!scan.s)return 'incomplete'
 return row.b===scan.b&&row.s===scan.s?'match':'conflict'
}
export function parseSpeech(text){
 let t=text.toLowerCase().replace(/[०-९]/g,n=>String('०१२३४५६७८९'.indexOf(n)))
 const nums='zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty'.split(' ')
 const hindi='शून्य एक दो तीन चार पांच छह सात आठ नौ दस ग्यारह बारह तेरह चौदह पंद्रह सोलह सत्रह अठारह उन्नीस बीस'.split(' ')
 const words='shunya ek do teen char paanch chhe saat aath nau das gyarah barah terah chaudah pandrah solah satrah atharah unnis bees'.split(' ')
 t=t.replace(/sattar?h|सतरह/g,'17').replace(/अट्ठारह/g,'18')
 for(let a of [nums,hindi,words])a.forEach((n,i)=>t=t.replace(new RegExp('(?<![\\p{L}\\p{M}])'+n+'(?![\\p{L}\\p{M}])','gu'),''+i))
 const bottle=t.match(/(?:bottle|बोतल|बॉटल|बी|\bb)\s*(?:number|नंबर|no\.?|b|बी)?[ :.-]*(\d{1,8})/i)?.[1]
 let sources=[]
 if(/hand[ -]?pump|हैंड\s*पंप|हैंडपंप|चापाकल/.test(t))sources.push('handpump')
 if(/school|स्कूल|विद्यालय/.test(t))sources.push('school')
 if(/\bwell\b|कुआ|कुए/.test(t))sources.push('well')
 return {bottle:bottle?'B-'+bottle:null,sources,safety:/safe|drinkable|potable|unsafe|drink|पीने|सुरक्षित|पीना|peene|pina|peena|certif|approv|approve|मंजूर/.test(t)}
}
