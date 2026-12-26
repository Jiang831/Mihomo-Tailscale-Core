-- Called only after the LuCI root POST and CSRF checks.
local h,fs,sys=...
local T="/tmp/mt-core"
local M="/etc/mt-openclash"
local I=T.."/inbox"
local function read(p) return ((fs.readfile(p) or ""):gsub("%s+$","")) end
local function put(n,v)
 local f=assert(io.open(I.."/"..n,"wb"))
 assert(f:write(v));assert(f:close())
end
local function value(n) local v=h.formvalue(n);assert(type(v)=="string");return v end
local function run(a,k)
 assert(sys.call("/usr/share/mt-core/settings.sh "..a.." "..(k or "").." >/dev/null 2>&1")==0)
end
local function process()
 local op=value("op")
 if op=="src_info" then
  local fp=""
  if fs.access(M.."/publisher.pub") then
   fp=sys.exec("openssl pkey -pubin -in /etc/mt-openclash/publisher.pub -outform DER 2>/dev/null | sha256sum | cut -d' ' -f1"):match("%x+")
  end
  return {url=read(M.."/source.url"),mode=read(M.."/source.mode"),fp=fp,last=read(T.."/source.last")}
 end
 if op=="src_save" then
  local url=value("url")
  local mode=value("mode")
  assert(mode=="local" or mode=="github" or mode=="auto")
  assert(#url<=512 and not url:find("[%s%c]") and not url:find("..",1,true))
  if url~="" then
   assert(url:match("^https?://[%w%.%-]+:?%d*[/%.%w_%-]*$"))
   local host,path=url:match("^(https?://[^/]+)(.*)$")
   url=path:gsub("/+$","")
   -- Accept the common root and previously saved feed URLs idempotently.
   url=url:gsub("/updates/openclash$",""):gsub("/updates/clients$",""):gsub("/updates$","")
   if not url:match("/router2$") then url=url.."/router2" end
   url=host..url.."/updates/openclash/"
   assert(#url<=512)
  else assert(mode=="github" or mode=="auto") end
  put("url",url);put("mode",mode);run("save");return {}
 end
 if op=="src_reset" then run("reset");return {} end
 if op=="src_key" or op=="src_trust" then
  local pem=value("pem")
  assert(#pem<4096 and not pem:find("PRIVATE") and not pem:find("%z"))
  put("pem",pem)
  if op=="src_key" then run("inspect");return {fp=read(I.."/fingerprint")} end
  local fp=value("fp");assert(#fp==64 and fp:match("^%x+$"))
  put("confirm",fp);run("trust");return {}
 end
 local k=value("kind")
 assert(k=="module" or k=="plugin" or k=="router")
 if op=="src_test" then run("test",k);return {plan=read(I.."/plan")} end
 if op=="src_begin" then
  local id=read("/proc/sys/kernel/random/uuid")
  assert(#id==36)
  for _,n in ipairs({"index","sig","asset","checked","plan"}) do put(n,"") end
  put("kind",k);put("id",id);return {id=id}
 end
 assert(k==read(I.."/kind") and value("id")==read(I.."/id"))
 if op=="src_chunk" then
  local n=value("part")
  local limit=({index=16384,sig=512,asset=({module=2097152,plugin=33554432,router=67108864})[k]})[n]
  assert(limit)
  local offset=tonumber(value("offset"))
  assert(read(I.."/checked")=="")
  local b=value("data")
  assert(#b<=32768 and b:match("^[%w+/]+=*%s*$"))
  local raw=assert(require("nixio").bin.b64decode(b))
  assert(#raw>0 and offset==fs.stat(I.."/"..n,"size") and offset+#raw<=limit)
  local f=assert(io.open(I.."/"..n,"ab"))
  assert(f:write(raw));assert(f:close());return {offset=offset+#raw}
 end
 if op=="src_check" then
  run("check",k);return {plan=read(I.."/plan")}
 end
 assert(op=="src_apply")
 assert(value("plan")==read(I.."/plan"))
 run("apply",k);put("id","");return {started=true}
end
if sys.call('test ! -L /tmp/mt-core && test "$(stat -c %u:%a /tmp/mt-core)" = 0:700')~=0 then return {ok=false} end
if not fs.access(I) then fs.mkdir(I,"700") end
if not fs.mkdir(I.."/busy","700") then return {ok=false,busy=true} end
local ok,x=pcall(process)
fs.rmdir(I.."/busy")
if not ok then return {ok=false} end
x.ok=true;return x
