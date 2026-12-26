from pathlib import Path as P
import tarfile,io,hashlib,json,re
d=P(__file__).parent
m=d/'module'
meta=json.loads((m/'module.json').read_text())
sha=lambda b:hashlib.sha256(b).hexdigest()
ipk=m/meta['name']
assert sha(ipk.read_bytes())==meta['sha256']
with tarfile.open(ipk) as pkg:
 with tarfile.open(fileobj=io.BytesIO(pkg.extractfile('./data.tar.gz').read())) as t:
  lines=t.extractfile('./usr/share/mt-core/files.sha').read().decode().splitlines()
  for line in lines:
   h,n=line.split('  /')
   assert sha(t.extractfile('./'+n).read())==h==sha((m/'files'/n).read_bytes())
 with tarfile.open(fileobj=io.BytesIO(pkg.extractfile('./control.tar.gz').read())) as c:
  for name in ('preinst','postinst','prerm'):
   entry=c.getmember('./'+name)
   assert entry.mode==0o755 and c.extractfile(entry).read()==(m/name).read_bytes()
  assert ('Version: '+meta['version']+'\n').encode() in c.extractfile('./control').read()
assert meta['size']==ipk.stat().st_size
print('control scripts and metadata OK')
