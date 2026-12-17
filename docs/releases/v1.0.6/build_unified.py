"""Local offline Windows package gate. Never installs or publishes."""
import argparse,sys,os,shutil,subprocess,json,hashlib,re,uuid
from pathlib import Path
root=Path(__file__).resolve().parents[2]
repo=root/'worktrees/update-1217-verge'
w=root/'worktrees'
src=repo/'scripts/unified'
def digest(f):return hashlib.sha256(f.read_bytes()).hexdigest().upper()
def run(*args,**kwargs):
    subprocess.run(args,cwd=repo,check=True,**kwargs)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--package-only',action='store_true',help='Use an already compiled matching frontend and Windows client')
    args=p.parse_args()
    gate=subprocess.check_output([sys.executable,'-B',root/'tools/build_all_entry.py','--check','--offline'],cwd=root)
    result=json.JSONDecoder().raw_decode(gate.decode('utf-8').lstrip())[0]
    print('Native upstream gate:',result['status'],flush=True)
    if result['status']=='UPSTREAM_SUFFICIENT':
        print('Use the verified official migration and rollback instructions.')
        return
    rust=root/'testlab/local/cache/rust-windows-msvc-1.100.1'
    target='x86_64-pc-windows-msvc'
    assets=repo/'target'/target/'release'
    os.environ.update(CARGO_HOME=str(root/'w1217'),CARGO_NET_OFFLINE='true')
    os.environ['PATH']=os.pathsep.join([str(rust/(name+'-1.100.1-'+target)/name/'bin') for name in ['cargo','rustc']]+[os.environ['PATH']])
    if not args.package_only:
        sys.path.insert(0,str(w/'clashverge-t-branding'))
        import build_desktop as b
        b.RUST_VERSION='1.100.1'
        cargo,env=b.tool_environment(w/'clashverge-t-branding/toolchain/native/msvc',rust)
        env.update(CARGO_HOME=str(root/'w1217'),CARGO_NET_OFFLINE='true')
        run(shutil.which('pnpm.cmd'),'run','web:build')
        run(cargo,'build','--locked','--offline','--release','--target',target,'-j','6','-p','clash-verge','--bin','clash-verge',env=env)
    run(shutil.which('pnpm.cmd'),'exec','vitest','run')
    client=assets/'clash-verge.exe'
    work=repo/'target/unified'/digest(client)
    # Locate the preserved, verified 1.0.5 payload even if another build directory exists.
    import gzip
    for gz in w.glob('repair105-*/client.gz'):
        if hashlib.sha256(gzip.decompress(gz.read_bytes())).hexdigest()=='a213e73bd7596fc827a4b1257a57a28df0fdcc334d88ace395ab80bcd4a939e7':
            os.environ['PREVIOUS_GZIP']=str(gz);break
    else:raise RuntimeError('Missing v1.0.5 payload for migration tests')
    run(sys.executable,'-B',src/'prepare.py','--test')
    cli=root/'testlab/local/cache/tauri-cli-2.12.3/node_modules/@tauri-apps/cli/tauri.js'
    run('node',cli,'bundle','--target',target,'--bundles','nsis','--no-binary-patching','--config',work/'config.json')
    exe,=(assets/'bundle/nsis').glob('*setup.exe')
    run('7z','t',exe,stdout=subprocess.DEVNULL)
    extract=work/uuid.uuid4().hex
    run('7z','x','-y',exe,'-o'+str(extract),stdout=subprocess.DEVNULL)
    payload=json.loads((work/'payload.json').read_text())
    for name,h in payload.items():
        allfiles=list(extract.rglob(Path(name).name))
        if not allfiles or any(digest(f)!=h for f in allfiles):raise ValueError(name)
    helpers=list(extract.rglob('Upgrade.exe'))
    if not helpers or any(digest(f)!=digest(work/'Upgrade.exe') for f in helpers):raise ValueError('migration helper')
    version=re.search("buildTag = 'v([0-9.]+)'",(repo/'src/services/project-release.ts').read_text()).group(1)
    out=root/'安装包'/('Windows-'+version+'-unified')/digest(exe)[:12]
    out.mkdir(parents=True,exist_ok=True)
    dest=out/('ClashVerge-T-'+version+'-x64-setup.exe')
    shutil.copyfile(exe,dest)
    if digest(dest)!=digest(exe):raise ValueError('copy')
    (out/'SHA256SUMS.txt').write_text(digest(dest)+'  '+dest.name+'\n')
    (out/'payload.json').write_text(json.dumps(payload,indent=2))
    print('PASS verified full NSIS payload',len(payload),digest(dest),dest)
if __name__=='__main__':main()

