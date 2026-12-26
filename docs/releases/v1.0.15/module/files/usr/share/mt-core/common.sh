hash(){ sha256sum "$1" | cut -d' ' -f1; }
put(){ t=$(mktemp "$2.XXXXXX"); cp -p "$1" "$t"; cmp "$1" "$t"; mv -f "$t" "$2"; }
state(){
 printf '{"code":"%s","backup":"%s"}\n' "$1" "${backup:-}" > "$T/state.$$"
 mv "$T/state.$$" "$T/state"
}
probe(){
 for route in version proxies configs rules;do
  ruby -ryaml -e 'puts "Authorization: Bearer "+YAML.load_file(ARGV[0],aliases:true)["secret"].to_s' "$cfg" | curl -q -fsS --noproxy '*' -m 4 -H @- "http://127.0.0.1:9090/$route" -o "$T/response" || return 1
  lua "$D/read.lua" "$route" "$T/response" || return 1
  rm -f "$T/response"
 done
 netstat -lnt |grep -q ':7893 .*LISTEN'
}
