from pathlib import Path as P
import json,tarfile,hashlib,gzip,io
root=P(__file__).resolve().parent
version=(root/'files/usr/share/mt-core/version').read_text().strip()
pkg='luci-app-mt-openclash'
name=f'{pkg}_{version}_all.ipk'
sha=lambda b:hashlib.sha256(b).hexdigest()
def tgz(items):
 b=io.BytesIO()
 with tarfile.open(fileobj=b,mode='w',format=tarfile.USTAR_FORMAT) as tf:
  for n in sorted({str(parent) for f in items for parent in P(f).parents if str(parent)!='.'}):
   m=tarfile.TarInfo('./'+P(n).as_posix()+'/');m.type=tarfile.DIRTYPE;m.mode=0o755;tf.addfile(m)
  for n,(buf,mode) in sorted(items.items()):
   m=tarfile.TarInfo('./'+n);m.mode=mode;m.size=len(buf)
   tf.addfile(m,io.BytesIO(buf))
 return gzip.compress(b.getvalue(),mtime=0)
files={}
for f in sorted((root/'files').rglob('*')):
 if f.is_file():
  n=f.relative_to(root/'files').as_posix()
  files[n]=(f.read_bytes(),0o755 if n.endswith('.sh') or n.startswith('etc/init.d/') else 0o644)
files['usr/share/mt-core/files.sha']=(''.join(sha(data)+'  /'+n+'\n' for n,(data,_) in files.items()).encode(),0o644)
control=f"""Package: {pkg}
Version: {version}
Architecture: all
Depends: luci-compat, curl, ca-bundle, bash, ruby, ruby-yaml, openssl-util, jsonfilter
Section: luci
Maintainer: Mihomo-Tailscale-Core
License: GPL-3.0-only
Description: Manual core management and local integration repair for OpenClash on x86_64.
"""
ctrl={'control':(control.encode(),0o644)}
for n in ['preinst','postinst','prerm']:ctrl[n]=((root/n).read_bytes(),0o755)
buf=tgz({'debian-binary':(b'2.0\n',0o644),'control.tar.gz':(tgz(ctrl),0o644),'data.tar.gz':(tgz(files),0o644)})
if (root/name).exists() and (root/name).read_bytes()!=buf: raise ValueError('same version conflict')
(root/name).write_bytes(buf)
(root/'module.json').write_text(json.dumps(dict(name=name,version=version,sha256=sha(buf),size=len(buf)),indent=2)+'\n','utf8')
print(name,len(buf),sha(buf))
