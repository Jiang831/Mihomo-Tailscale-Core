import fs from 'node:fs'
import path from 'node:path'
import {brotliDecompressSync} from 'node:zlib'
import assert from 'node:assert/strict'
const build='target/x86_64-pc-windows-msvc/release'
const roots=fs.readdirSync(build+'/build/clash-verge').map(d=>build+'/build/clash-verge/'+d+'/out/tauri-codegen-assets').filter(fs.existsSync)
const chunks=new Map()
for(const root of roots)for(const name of fs.readdirSync(root).filter(n=>n.endsWith('.js'))){
  const bytes=fs.readFileSync(path.join(root,name))
  let js
  try{js=brotliDecompressSync(bytes)}catch{js=bytes}
  if(js.includes('v1.0.5-rc.1') && !js.includes('v1.0.4-rc.2') || js.includes('编译版项目') || js.includes('检查编译版更新')) chunks.set(name,{bytes,js})
}
const jsFiles=fs.readdirSync('dist/assets').filter(n=>n.endsWith('.js')).map(n=>fs.readFileSync('dist/assets/'+n))
const binary=process.argv[2] && fs.readFileSync(process.argv[2])
let main=false
for(const [name,{bytes,js}] of chunks){
 if(!jsFiles.some(x=>x.equals(js)))continue
 if(js.includes('v1.0.5-rc.1') && !js.includes('v1.0.4-rc.2') && js.includes('Mihomo-Tailscale-Core'))main=true
 if(binary)assert(binary.includes(bytes),'missing '+name)
 console.log('matched',name,js.length)
}
assert(main,'missing current frontend')



