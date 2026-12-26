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
