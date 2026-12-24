local mode,path=arg[1],arg[2]
if mode=="elf" then
 local h=assert(io.open(path,"rb")):read(20)
 assert(h:sub(1,6)==string.char(127,69,76,70,2,1) and h:sub(19,20)==string.char(62,0))
 return
end
local function read(file)
 return assert(require('luci.jsonc').parse(assert(io.open(file)):read("*a")))
end
local x=read(path)
local name="clash-linux-amd64-v1.tar.gz"
local function asset(release)
 assert(release.draft==false and release.prerelease==false)
 assert(release.tag_name:match("^v%d+%.%d+%.%d+$") and #release.tag_name<40)
 local found
 for _,a in ipairs(release.assets) do
  if a.name==name then
   assert(not found and a.state=="uploaded")
   found=a
  end
 end
 return found
end
if mode=="plugin" then
 assert(x.draft==false and x.prerelease==false and x.tag_name:match("^v?%d+%.%d+%.%d+$"))
 local found
 for _,a in ipairs(x.assets) do
  local v=a.name:match("^luci%-app%-openclash_(%d+%.%d+%.%d+)_all%.ipk$") or a.name:match("^luci%-app%-openclash_(%d+%.%d+%.%d+%-r?%d+)_all%.ipk$")
  if v then
   assert(not found and a.state=="uploaded" and a.size>0 and a.size<33554432)
   local digest=assert(a.digest:match("^sha256:([a-f0-9]+)$"))
   assert(#digest==64)
   found=table.concat({x.tag_name,v,digest,tostring(a.size)}," ")
  end
 end
 print(assert(found))
elseif mode=="tag" then
 print(asset(x) and x.tag_name or "missing")
elseif mode=="plan" then
 local release=read("release")
 local a=release.fallback and {size=x.size} or assert(asset(release))
 assert(x.arch=="linux-amd64-v1" and x.name==name)
 assert(x.version:match("^alpha%-g[0-9a-f]+$") and #x.version>=14 and #x.version<=47)
 for _,v in ipairs({x.sha256,x.core_sha256}) do assert(#v==64 and v:match("^[0-9a-f]+$")) end
 assert(x.sha256 and x.core_sha256 and a.size==x.size and x.size>0 and x.size<67108864)
 assert(x.core_size>0 and x.core_size<=134217728)
 if a.digest then assert(a.digest=="sha256:"..x.sha256) end
 print(x.version,x.sha256,x.core_sha256,x.size,x.core_size)
elseif mode=="version" then print(assert(x.version))
elseif mode=="proxies" then local n=0;for k in pairs(x.proxies) do n=n+1 end;assert(n>0);print(n)
elseif mode=="configs" then assert(x["mixed-port"]==7893);print(x.mode,x["mixed-port"])
elseif mode=="rules" then assert(#x.rules>0);print(#x.rules)
else error("bad mode") end
