# Only operate on the generated runtime copy. Never edit config/ or a provider.
require 'yaml'
def read_yaml(path)
  YAML.load_file(path, aliases: true)
end
def project(doc)
  nodes = doc.fetch('proxies', [])
  names = nodes.map { |p| p.fetch('name') }
  raise 'duplicate names' unless names.uniq.size == names.size
  hidden = nodes.select { |p| p['type'].to_s.downcase == 'nexo' }.map { |p| p.fetch('name') }
  return 0 if hidden.empty?
  nodes.reject! { |p| hidden.include?(p['name']) }
  raise 'no compatible proxies' if nodes.empty?
  doc.fetch('proxy-groups', []).each do |group|
    list = group['proxies']
    next unless list && list.any? { |n| hidden.include?(n) }
    group['proxies'] = list.reject { |n| hidden.include?(n) }
    if group['proxies'].empty? && (group['use'] || []).empty? && !group['include-all'] && !group['include-all-proxies']
      raise 'empty proxy group'
    end
  end
  hidden.size
end
def write_yaml(file,doc)
  File.open(file,'wx',0600) { |io| io.write(YAML.dump(doc)) }
  raise 'serialization changed data' unless read_yaml(file) == doc
end
action,src,dst,cache = ARGV
case action
when 'mask','reload'
  raise 'unsafe runtime file' unless File.file?(src) && !File.symlink?(src)
  doc = read_yaml(src)
  n = project(doc)
  if action == 'mask'
    n.zero? ? File.binwrite(dst, File.binread(src)) : write_yaml(dst,doc)
  elsif n > 0
    raise 'unexpected path' unless File.dirname(src) == '/tmp' && File.basename(src).match?(/\.ya?ml\z/i)
    root = '/etc/mt-openclash/pair'
    tmp = src + '.mt-' + Process.pid.to_s
    write_yaml(tmp,doc)
    saved = root + '/reload-' + Process.pid.to_s
    File.open(saved,'wx',0600) { |f| f.write(File.binread(src)) }
    File.rename(saved,root+'/reload.yaml')
    File.rename(tmp,src)
  end
  puts n
when 'restore'
  current = read_yaml(src)
  restored = false
  [cache+'/reload.yaml',cache+'/full.yaml'].each do |file|
    next unless File.file?(file) && !File.symlink?(file)
    full = read_yaml(file)
    filtered = read_yaml(file)
    n = project(filtered)
    next if n.zero?
    # Only reverse an exact projection. Keep OpenClash's regenerated non-node fields.
    next unless %w[proxies proxy-groups].all? { |k| filtered[k] == current[k] }
    if current == filtered
      File.binwrite(dst,File.binread(file))
    else
      %w[proxies proxy-groups].each { |k| current[k] = full[k] if full.key?(k) }
      write_yaml(dst,current)
    end
    puts n
    restored = true
    break
  end
  unless restored
    raise 'runtime changed' if File.file?(cache+'/full.yaml') && project(read_yaml(cache+'/full.yaml')) > 0
    File.binwrite(dst,File.binread(src))
    puts 0
  end
else
  raise 'invalid mode'
end
