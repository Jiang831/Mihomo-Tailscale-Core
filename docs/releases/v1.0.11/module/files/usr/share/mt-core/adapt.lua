-- Generate candidates offline. No configuration evaluation or downloads.
local dir=arg[1]
local function read(n) local f=assert(io.open(dir.."/"..n));local s=f:read("*a");f:close();return s end
local function save(n,s) local f=assert(io.open(dir.."/"..n,"w"));assert(f:write(s));f:close() end
local function once(s,a,b)
 local i,j=s:find(a,1,true)
 assert(i and not s:find(a,j+1,true),"incompatible anchor")
 return s:sub(1,i-1)..b..s:sub(j+1)
end
local shell=read("sub")
local hook=[=[   # mt-openclash: local adapter
   if [ -r /etc/mt-openclash/providers/handler.sh ]; then
      if . /etc/mt-openclash/providers/handler.sh; then return 0; fi
   else
      LOG_ERROR "Local subscription adapter unavailable"
      exit_code=1
      return 0
   fi
]=]
if arg[2]=="private" then
 if shell:find("# mt-openclash:",1,true) then shell=once(shell,hook,"") end
 local anchor=[=[   if [ -n "$2" ] && [ "$2" != "$CONFIG_FILE" ] && [ "$2" != "$name" ]; then
      return
   fi

]=]
 local tail='   if [ "$keyword_option" -eq 1 ]; then'
 local start=assert(shell:find("sub_info_get()",1,true))
 local stop=assert(shell:find(anchor..tail,start,true))
 save("context",shell:sub(start,stop+#anchor-1))
 shell=once(shell,anchor..tail,anchor..hook..tail)
end
save("sub.new",shell)
local page=read("page")
local inc='<% include("mt_openclash/panel") %>'
local body='<div class="select-popup-body" id="addr-list-body">'
if page:find(inc,1,true) then page=once(page,inc..body,body) end
save("page.new",once(page,body,inc..body))
local html=read("status")
local id='id="core-version-display"'
local kind=[=[ data-build-kind="<% local digest = (require('luci.sys').exec('sha256sum /etc/openclash/core/clash_meta 2>/dev/null') or ''):match('^%x+'); write((digest == '33766804e2b8c68b382d322ef3eb2e46a8f0ecbf0e218c6050d27add6f108f45' or (digest and digest == ((require('nixio.fs').readfile('/usr/share/mt-core/known') or ''):match('^%x+')))) and 'enhanced' or digest == 'cb52530a3140afc77e937c482d06593ac0c81c367b07c92db145d14d1f3dad1a' and 'stock' or 'unknown') %>"]=]
if not html:find(id..kind,1,true) then html=once(html,id..">",id..kind..">") end
local n
html,n=html:gsub("(translate_js%?f=status&v=)([%w%.%-]+)(&l=)",function(a,v,b) return a..v:gsub("%-alpha02$",""):gsub("%-mt1$","").."-mt1"..b end)
assert(n==1)
save("status.new",html)
local js=read("js")
local old='l=a&&a!==""&&a!=="loading..."&&a!==o,s=DOMCache.core_version_display'
local new='l=/^alpha-g[0-9a-f]+$/i.test(o)&&/^alpha-g[0-9a-f]+$/i.test(a)&&a!==o,s=DOMCache.core_version_display'
local last='DOMCache.core_version_display.title=""}}function i(a)'
local msg='DOMCache.core_version_display.title="";var box=DOMCache.core_version_display,kind=box.dataset.buildKind;DOMCache.core_version_text.removeAttribute("title");box.title=(l?box.title+" | ":"")+(kind==="enhanced"?"增强版 · 已合入协议补丁":kind==="stock"?"原版 · 未合入增强补丁":"未识别此核心 · 无法确认增强补丁") + " | 有更新请使用增强核心入口，直接更新会覆盖增强功能。"}}function i(a)'
if not js:find(new,1,true) then js=once(once(js,old,new),last,msg)
else assert(js:find('box.dataset.buildKind',1,true) and js:find('DOMCache.core_version_display',1,true)) end
save("js.new",js)
local p=require("luci.template.parser")
for _,n in ipairs({"page","status","js"}) do assert(p.parse(dir.."/"..n..".new")) end
