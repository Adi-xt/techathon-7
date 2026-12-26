import {verdict,validate,parseSpeech} from './public/model.js'
import assert from 'node:assert/strict'
const rows=[0,1,2,3].map(i=>({b:'B-'+(17+i),s:'S-'+(101+i),source:'Site '+i}))
validate(rows)
assert.throws(()=>validate([rows[0],rows[0]]))
function perms(l){return l.length?l.flatMap((v,j)=>perms(l.filter((_,i)=>i!==j)).map(p=>[v,...p])):[[]]}
let conflicts=0,missing=0,correct=0,baseline=0
for(let order of perms(rows.map(r=>r.s))){
 const scans=order.map((s,i)=>({s,b:rows[i].b}))
 if(new Set(scans.map(s=>s.s)).size===4)baseline++
 if(scans.some((a,i)=>verdict(rows[i],a)==='conflict'))conflicts++;else correct++
 for(let i=0;i<4;i++)if(verdict(rows[i],{b:scans[i].b})==='incomplete')missing++
}
assert.deepEqual([baseline,conflicts,correct,missing],[24,23,1,96])
assert.equal(parseSpeech('स्कूल के नल से सैंपल लिया बोतल नंबर सत्रह है').bottle,'B-17')
assert.equal(parseSpeech('School tap, bottle 18').bottle,'B-18')
assert.equal(parseSpeech('kya yeh paani safe hai').safety,true)
console.log('120 synthetic cases passed. 23 conflicts, 1 unchanged, 96 incomplete. Speech parsing checks passed.')
