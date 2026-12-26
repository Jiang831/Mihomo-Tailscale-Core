-- Run from modules/openclash with Lua 5.1 or later. Stub file and form I/O only.
local env=setmetatable({},{__index=_G})
local writes={}
env.io={open=function(p)
  local n=p:match("([^/]+)$")
  return {write=function(_,v) writes[n]=v;return true end,close=function()return true end}
end}
local src="module/files/usr/share/mt-core/source.lua"
local fn
if setfenv then fn=setfenv(assert(loadfile(src)),env) else fn=assert(loadfile(src,"t",env)) end
local yes=function()return true end
local function save(url)
  writes={}
  local data={op="src_save",mode="local",url=url}
  return fn({formvalue=function(k)return data[k]end},{access=yes,mkdir=yes,rmdir=yes},{call=function()return 0 end}).ok
end
for _,root in ipairs({"http://nas/MyClash","https://router2","https://nas:8081/custom/a-b"}) do
 for _,suffix in ipairs({"","/","/updates","/updates/clients/","/updates/openclash/","/router2","/router2/updates/openclash/","/updates/openclash2/"}) do
  assert(save(root..suffix) and writes.url==root.."/updates/openclash/" and writes.mode=="local",root..suffix)
 end
end
for _,url in ipairs({"","file:///tmp","http://a/../b","http://u:p@nas","http://nas?a","http://nas/a b","http://nas/"..string.rep("a",495)}) do
 assert(not save(url) and not writes.url,url)
end
print("PASS root routing 24 cases, 7 invalid inputs")

for _,op in ipairs({"src_test","src_begin","src_check","src_apply"}) do
 local data={op=op,kind="plugin"}
 local launched=false
 local r=fn({formvalue=function(k)return data[k]end},{access=yes,mkdir=yes,rmdir=yes},{call=function(cmd)if cmd:find("settings.sh",1,true) then launched=true end return 0 end})
 assert(not r.ok and not launched)
end
print("PASS retired target rejected")
