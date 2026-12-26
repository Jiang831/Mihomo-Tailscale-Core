from pathlib import Path as P
import subprocess as sp,tempfile,re
d=P(__file__).resolve().parent
html=next((d/'module').rglob('panel.htm')).read_text('utf8')
assert len(re.findall(' id="([^"]+)"',html))==len(set(re.findall(' id="([^"]+)"',html)))
pre="""<!doctype html><meta charset="utf-8"><style>body{font:14px Arial;background:#20252e;color:white}input,select,textarea{color:white;background:#253244;border:1px solid #607189;border-radius:5px;padding:6px}</style>
<script>
let state={mode:'auto',url:''},fault='',ops=[];
window.onerror=m=>parent.document.title='ERROR '+m;
window.confirm=()=>{throw Error('native')};
window.fetch=async(_,o)=>{
 const b=Object.fromEntries(o.body),op=b.op;ops.push(op);
 if(op==='src_save'&&!fault)state={mode:b.mode,url:'http://nas/MyClash/updates/openclash2/'};
 return {ok:fault!=='403',json:async()=>op==='status'?{mode:'on',health:'ok',code:'idle',pin:'abc',module:'2.0.6',previous:{version:'2.0.3',size:1024},saved:{tag:'local',version:'1',size:1024,sha:'abc'},plugin:'0.48.002',layer:'on',core:'on'}:{...state,ok:true,plan:'test',fp:'a'.repeat(256),id:'1',offset:1}}
};
</script>"""
post="""<script>
window.onload=async()=>{
 const e=n=>document.getElementById('ms-'+n),a=(x,n)=>{if(!x)throw Error(n)},msg=()=>e('result').textContent;
 try{
 const mt=n=>document.getElementById('mt-'+n),box=mt('confirm');
 const checkDialog=async(fn,accept=false)=>{
  let n=ops.length,done=fn();parent.document.title='open '+n;
  for(let i=0;i<20&&!box.open;i++)await Promise.resolve();
  a(box.open,'closed '+n);
  let r=box.getBoundingClientRect();
  a(Math.abs(r.left+r.width/2-document.documentElement.clientWidth/2)<2&&Math.abs(r.top+r.height/2-document.documentElement.clientHeight/2)<2,'center '+JSON.stringify(r));
  a(box.scrollWidth<=box.clientWidth&&mt('confirm-body').scrollWidth<=mt('confirm-body').clientWidth,'dialog overflow');
  a(document.activeElement===mt('no'),'focus');
  let before=ops.length;
  mt(accept?'yes':'no').click();parent.document.title='waiting '+n;await done;
  a(!box.open&&(accept?ops.length>before:ops.length===before),'actions');
 };
 window.scrollTo(0,500);
 for(let n of ['toggle','restore','undo'])await checkDialog(mt(n).onclick);
 document.body.style.color='#123';
 await checkDialog(e('reset').onclick);
 e('key').value='-----BEGIN PUBLIC KEY-----';
 await checkDialog(e('trust').onclick);
 await checkDialog(e('reset').onclick,true);
 a(ops.includes('src_info'),'info');
 a(document.body.scrollWidth<=document.body.clientWidth,'overflow '+document.body.scrollWidth);
 e('url').value='http://nas/MyClash/';e('mode').value='local';
 const saving=e('save').onclick();a(msg().includes('正在保存'),'busy');await saving;
 a(msg().includes('已保存并核对')&&e('url').value.endsWith('/updates/openclash2/'),'readback');
 for(const path of ['','/router2/','/updates/openclash/','/updates/openclash2/','/updates/clients/','/router2/updates/openclash/']){
  e('url').value='http://nas/MyClash'+path;await e('save').onclick();
  a(msg().includes('已保存并核对')&&e('url').value==='http://nas/MyClash/updates/openclash2/','path '+path)
 }
 await e('test').onclick();a(msg().includes('未安装'),'test');
 fault='403';await e('save').onclick();a(msg().includes('会话'),'403');
 fault='changed';e('mode').value='github';await e('save').onclick();a(msg().includes('不一致'),'mismatch');
 fault='';e('url').value='bad';await e('save').onclick();a(msg().includes('请填写'),'invalid');
 await e('check').onclick();a(e('offresult').textContent.includes('请选择')&&msg().includes('请填写'),'split');
 for(const n of ['index','sig','asset']){const dt=new DataTransfer();dt.items.add(new File(['a'],'a'));e(n).files=dt.files}
 e('offkind').value='router';await e('check').onclick();a(!e('apply').disabled&&e('offresult').textContent.includes('增强核心'),'upload');
 await checkDialog(e('apply').onclick);
 e('offkind').dispatchEvent(new Event('change',{bubbles:true}));a(e('apply').disabled,'invalidate');
 e('language').value='en';e('language').onchange();a(document.querySelector('[data-en]').textContent.startsWith('Switch'),'lang');
 parent.document.title='PASS '+innerWidth+' body='+document.body.clientWidth+' '+ops.join(',');
 }catch(err){parent.document.title='FAIL '+err.message+' '+msg()}
}
</script>"""
for w in [320,390,1280]:
 with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as td:
  content=P(td)/'frame.html';content.write_text(pre+f'<style>body{{max-width:{w}px}}</style>'+html+post,'utf8')
  import html as escape_html
  f=P(td)/'ui.html'
  f.write_text(f'<iframe style="width:{w}px;height:650px;border:none" srcdoc="{escape_html.escape(content.read_text("utf8"),quote=True)}"></iframe>','utf8')
  r=sp.run([r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe','--headless','--disable-gpu','--disable-background-networking','--no-first-run','--user-data-dir='+td+'/profile','--window-size='+str(w)+',1000','--virtual-time-budget=4000','--dump-dom',f.as_uri()],capture_output=True,timeout=30)
  m=re.search('<title>(.*?)</title>',r.stdout.decode('utf8','replace'),re.S)
  print(ascii(m[1]) if m else (r.stdout[:300],r.stderr[-200:]));assert m and m[1].startswith('PASS '+str(w)+' ')
