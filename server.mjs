import {createServer} from 'node:http'
import {readFileSync, readdirSync,statSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
import {join,relative,extname} from 'node:path'
import {execFile} from 'node:child_process'
const root=fileURLToPath(new URL('./public/',import.meta.url))
const files=new Map()
function list(dir){for(let e of readdirSync(dir,{withFileTypes:true})){
 if(e.name.startsWith('.'))continue
 let file=join(dir,e.name)
 if(e.isDirectory())list(file)
 else if(e.isFile())files.set('/'+relative(root,file).replaceAll('\\','/'),file)
}}
list(root)
const mime={'.js':'text/javascript','.mjs':'text/javascript','.html':'text/html','.css':'text/css','.wasm':'application/wasm','.jpg':'image/jpeg','.png':'image/png','.svg':'image/svg+xml','.json':'application/json','.woff2':'font/woff2','.webmanifest':'application/manifest+json'}
const port=Number(process.env.PORT||4873)
const url='http://localhost:'+port
const open=()=>{if(process.argv.includes('--open'))execFile('open',[url])}
createServer((req,res)=>{
 const path=req.url.split('?')[0]
 res.setHeader('X-Content-Type-Options','nosniff')
 res.setHeader('Content-Security-Policy',"default-src 'self'; connect-src 'self' data: blob:; img-src 'self' data: blob:; media-src 'self' data: blob:; style-src 'self' 'unsafe-inline'; script-src 'self' 'wasm-unsafe-eval' blob:; worker-src 'self' blob:; frame-ancestors 'none'; object-src 'none'")
 if(path==='/speech/vosk-worker.js')res.setHeader('Content-Security-Policy',"default-src 'none'; script-src 'self' 'unsafe-eval'; connect-src 'self' data: blob:")
 res.setHeader('Cache-Control','no-cache')
 if(path==='/assets.json'){res.setHeader('Content-Type','application/json');return res.end(JSON.stringify([...files.keys()].filter(s=>s!='/sw.js'&&!s.includes('LICENSE'))))}
 const file=files.get(path==='/'?'/index.html':path)
 if(!file){res.writeHead(404);return res.end()}
 res.setHeader('Content-Type',mime[extname(file)]||'application/octet-stream')
 res.end(readFileSync(file))
}).on('error',e=>{if(e.code==='EADDRINUSE'&&process.argv.includes('--open'))open();else throw e}).listen(port,'127.0.0.1',()=>{console.log('JalSaakshi AI   '+url+'   Ctrl+C to stop');open()})
