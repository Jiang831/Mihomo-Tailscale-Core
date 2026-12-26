module("luci.controller.mt_core",package.seeall)
function index()
 entry({"admin","services","mt_openclash"},template("mt_openclash/index"),_("OpenClash 增强管理"),51)
 entry({"admin","services","mt_openclash","action"},post("action_mt"))

end
function action_mt()
 local d=require "luci.dispatcher"
 local h=require "luci.http"
 local fs=require "nixio.fs"
 if d.context.authuser~="root" or not d.context.authtoken or not d.test_post_security() then h.status(403,"Forbidden");return end
 h.header("Cache-Control","no-store")
 h.prepare_content("application/json")
 local act=h.formvalue("op")
 local function send(msg) h.write_json(msg) end
 local sys=require "luci.sys"
 if type(act)=="string" and act:match("^src_") then
  local fn=assert(loadfile("/usr/share/mt-core/source.lua"))
  local reply=fn(h,fs,sys)
  send(reply);return
 end
 local function status()
  local s=fs.readfile("/tmp/mt-core/state")
  local x=s and require("luci.jsonc").parse(s) or {code="idle"}
  local out={code=x.code,installed=(fs.readfile("/usr/share/mt-core/installed") or ""):match("v%d+%.%d+%.%d+")}
  out.module=(fs.readfile("/usr/share/mt-core/version") or ""):match("[%d.]+")
  out.health=(fs.readfile("/tmp/mt-core/health") or ""):match("%a+")
  out.openclash=(fs.readfile("/usr/lib/opkg/info/luci-app-openclash.control") or ""):match("Version: ([%w%.%-]+)")
  local info=sys.exec("/usr/share/mt-core/module.sh info 2>/dev/null") or ""
  local mv,ms,mt,prior=info:match("^([%d.]+)%s+(%d+)%s+([%d%-]+ [%d:]+)%s*([%d.]*)")
  if mv then out.previous={version=mv,size=tonumber(ms),stamp=mt,compat=prior and prior~="" and prior~=mv} end
  if not ({maintenance=true,checking=true,installing=true,restoring=true,switching=true})[x.code] then
   local line=sys.exec("/usr/share/mt-core/run.sh info 2>/dev/null") or ""
   local tag,ver,size,stamp,sha=line:match("^([%w%.]+) ([%w%-]+) (%d+) ([%d%-]+ [%d:]+) (%x+)%s*$")
   if sha and #sha==64 then out.saved={tag=tag,version=ver,size=tonumber(size),stamp=stamp,sha=sha} end
  end
  if not ({checking=true,installing=true,restoring=true,switching=true,maintenance=true})[x.code] then
   local line=sys.exec("/usr/share/mt-core/mode.sh info 2>/dev/null") or ""
   out.mode,out.core,out.layer,out.pin=line:match("^(%a+) (%a+) (%a+) (%x+)")
  end
  if out.mode=="on" then
   out.build=sys.exec("/etc/openclash/core/clash_meta -v 2>/dev/null"):match("^%S+%s+%S+%s+(alpha%-g%x+)")
  end
  local last=fs.readfile("/tmp/mt-core/source.last") or ""
  out.kind,out.origin=last:match("^(%a+) (%a+)")
  return out
 end
 if act=="status" then send(status());return end
 if act=="enable" or act=="disable" or act=="reapply" then
  local pin=h.formvalue("sha")
  if type(pin)~="string" or #pin~=128 or not pin:match("^[0-9a-f]+$") then send({code="expired"});return end
  local rc=sys.call("/usr/share/mt-core/mode.sh "..act.." "..pin.." </dev/null >/dev/null 2>&1")
  send(rc==0 and status() or {code="expired"});return
 end
 local arg="update"
 if act=="restore" then
  local sha=h.formvalue("sha")
  if type(sha)~="string" or #sha~=64 or not sha:match("^[0-9a-f]+$") then send({code="expired"});return end
  arg="restore "..sha
 elseif act=="module" or act=="undo" or act=="repair" then
  local rc=sys.call("/usr/share/mt-core/module.sh "..act.." </dev/null >/dev/null 2>&1")
  send(rc==0 and status() or {code="busy"});return
 elseif act~="update" then h.status(400,"Bad Request");return end
 local rc=sys.call("/usr/share/mt-core/run.sh "..arg.." </dev/null >/dev/null 2>&1")
 send(rc==0 and status() or {code="busy"})
end
