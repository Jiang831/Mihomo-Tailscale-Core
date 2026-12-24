const fs=require('fs'),vm=require('vm'),assert=require('assert');
const html=fs.readFileSync(__dirname+'/module/files/usr/lib/lua/luci/view/mt_openclash/panel.htm','utf8');
const src=html.split('<script>')[1].split('</script>')[0];
new vm.Script(src);
(async()=>{
for(const [mode,expected] of Object.entries({on:'disable',off:'enable',mixed:'reapply',changed:'reapply',pending:null})){
const el={},requests=[];
vm.runInNewContext(src.split('})();')[0]+'})();})();',{document:{getElementById:id=>el[id]??={style:{},parentNode:{}}},URLSearchParams,clearTimeout,setTimeout,window:{confirm:()=>true},fetch:async(url,o)=>{requests.push(o.body.get('op'));return {ok:true,json:async()=>({mode,code:'idle',core:'on',layer:'on',pin:'a'.repeat(128),health:'ok'})}}});
await new Promise(resolve=>setImmediate(resolve));
const b=el['mt-toggle'];
assert.equal(b.disabled,!expected);
await b.onclick();assert.equal(requests[1],expected);
console.log(mode,expected,'OK');
}
})();
