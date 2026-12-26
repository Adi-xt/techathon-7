import {pipeline, env} from './speech/transformers.min.js'
env.allowLocalModels=true
env.allowRemoteModels=false
env.localModelPath='/speech/'
env.useBrowserCache=false
env.backends.onnx.wasm.wasmPaths=location.origin+'/speech/'
env.backends.onnx.wasm.numThreads=1
let asr
self.onmessage=async({data})=>{
 try{
 asr ||= await pipeline('automatic-speech-recognition','whisper',{device:'wasm',dtype:'q8'})
 const out=await asr(data.wave,{language:data.lang,task:'transcribe',max_new_tokens:90})
 postMessage({text:out.text.trim()})
 }catch(e){console.error(e);postMessage({error:e.message})}
}
