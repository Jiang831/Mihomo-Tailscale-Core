from pathlib import Path as P
import subprocess as sp, tempfile,hashlib,os,shutil
d=P(__file__).resolve().parent
m=d/'module'
bash='C:/Program Files/Git/bin/bash.exe' if os.name=='nt' else '/bin/bash'
def sha(b):return hashlib.sha256(b).hexdigest()
def run(s,ok=True):
 r=sp.run([bash,'-eu','-c',s],cwd=root,capture_output=True)
 assert (r.returncode==0)==ok,(r.returncode,r.stderr[-650:],s[:60])
 return r.stdout
def put(n,b):
 p=root/n;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b);p.chmod(0o755)
def rewrite(s):
 for prefix in ['/etc/','/usr/','/www/','/tmp/mt-core']:
  s=s.replace(prefix,'$ROOT'+prefix)
 return s
def script(name):
 return 'export ROOT="$PWD"\n'+rewrite((m/name).read_text('utf8'))
with tempfile.TemporaryDirectory() as tmp:
 root=P(tmp)
 D='usr/share/mt-core/'
 M='etc/mt-openclash/'
 L='usr/lib/lua/luci/view/openclash/'
 J='www/luci-static/resources/openclash/js/status.js'
 S='usr/share/openclash/openclash.sh'
 C='etc/openclash/core/clash_meta'
 pre=script('preinst')
 post=script('postinst')
 run(pre,False)
 for name in ['mode.sh','common.sh']:
  put(D+name,script('files/'+D+name).replace('export ROOT="$PWD"\n#!/bin/sh','#!/bin/sh').encode())
 put('etc/init.d/mt-openclash',b'#!/bin/sh\nexit 0\n')
 for f in ['handler.sh','adapter']:put(M+'providers/'+f,b'#!/bin/sh\ntrue\n')
 run('cd '+M+'providers;sha256sum handler.sh adapter >files.sha')
 for v in ['1.2.1']:
  put(D+'version',(v+'\n').encode());put(M+'packages/current.version',(v+'\n').encode())
 put(M+'packages/current.ipk',b'old')
 put(M+'packages/current.sha',sha(b'old').encode())
 put(M+'packages/next.version',b'2.0.6')
 put(M+'packages/next.ipk',b'new')
 put(M+'packages/next.sha',sha(b'new').encode())
 put(D+'installed' ,b'v1.0.10\n')
 for path,value in [(C,'enhanced'),(S,'hook'),(L+'update.htm','managed-page'),(L+'status.htm','managed-status'),(J,'managed-js')]:
  put(path,value.encode())
 for f in ['sub','js','page','status']:put(M+'original/'+f,f.encode())
 put(D+'known',(sha(b'enhanced')+'\n').encode())
 run('sha256sum '+ ' '.join('"$PWD/'+p+'"' for p in [S,L+'update.htm',L+'status.htm',J])+' >'+M+'managed.sha')
 run('cd '+D+';sha256sum mode.sh common.sh >files.sha')
 run(pre,False)
 # Synthetic files replace only pinned digest literals in the isolated copy.
 import re
 for key,content in [('stock','official'),('base','sub'),('hook','hook'),('known','enhanced'),('save page ','page'),('save status ','status'),('save js ','js')]:
  pre=re.sub('(?m)^('+key+'=?)[a-f0-9]{64}$',lambda x:x[1]+sha(content.encode()),pre)
 run(pre,False)
 put(M+'migration/official',b'invalid');run(pre,False)
 put(M+'migration/official',b'official')
 put(L+'update.htm',b'drift');run(pre,False);put(L+'update.htm',b'managed-page')
 run('export MT204_CHECK_ONLY=1\n'+pre)
 assert not (root/M/'upgrade204').exists()
 run(pre)
 run(pre,False)
 run(post.replace('put "$U/js"','false\n put "$U/js"'),False)
 assert (root/L/'update.htm').read_bytes()==b'managed-page' and not (root/M/'pair').exists()
 run(post)
 assert (root/L/'update.htm').read_bytes()==b'page'
 assert (root/S).read_bytes()==b'hook' and (root/C).read_bytes()==b'enhanced'
 print('PASS migration, missing files, integrity, drift, interruption and retry')
 pre=pre.replace('ae5b733ea1040c1992698ebc25d16bf5c0278d5903f191f0df0cd80cbb510128',sha(b'fallback'))
 put(M+'source.url',b'http://nas/site/router2/updates/openclash/')
 put(M+'source.default',b'https://host:8080/other/updates/openclash/')
 for v in ['2.0.2','2.0.3','2.0.4','2.0.5','2.0.6']:
  for p in [D+'version',M+'packages/current.version']:put(p,(v+'\n').encode())
  if v=='2.0.4':
   put(M+'packages/previous.ipk',b'bad')
   run(pre,False)
   put(M+'packages/previous.ipk',b'fallback')
  run(pre);run(post)
  assert (root/M/'source.url').read_bytes()==b'http://nas/site/updates/openclash2/'
  assert (root/M/'source.default').read_bytes()==b'https://host:8080/other/updates/openclash2/'
  if v=='2.0.4': assert (root/M/'packages/rollback203.ipk').read_bytes()==b'fallback'
 put(M+'pair/pending/state',b'busy');run(pre,False)
 shutil.rmtree(root/M/'pair/pending')
 put(C,b'official');run(pre,False)
 put(S,b'sub');run(pre);run(post)
 put(M+'pair/'+sha(b'hook'),b'corrupt');run(pre,False)
 put(M+'packages/current.ipk',b'damaged');run(pre,False)
 print('PASS 2.x on/off, pending, mixed, corrupt backup and IPK')
