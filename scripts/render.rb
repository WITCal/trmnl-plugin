# Usage: ruby scripts/render.rb (tested with the liquid gem 5.14).
# It writes one HTML file for each mode, size and screen variant to tmp/:
# 2-bit landscape, 2-bit portrait, 1-bit, 4-bit and the B/W/R/Y color palette.
# Renders the plugin markup locally for a visual check. It is an approximation
# of the TRMNL renderer: it supports {% template %} and {% render %} from the
# Shared tab, and wraps each size the way a TRMNL screen and mashup do.
require "liquid"
require "json"

root = File.expand_path("..", __dir__)
src = File.join(root, "src")
fixtures = File.join(root, "fixtures")
out = File.join(root, "tmp")
Dir.mkdir(out) unless Dir.exist?(out)
shared = File.read(File.join(src, "shared.liquid"))
templates = {}
shared = shared.gsub(/\{%\s*template\s+(\w+)\s*%\}(.*?)\{%\s*endtemplate\s*%\}/m) do
  templates[Regexp.last_match(1)] = Regexp.last_match(2)
  ""
end

class MemoryFS
  def initialize(templates) = @templates = templates
  def read_template_file(name) = @templates.fetch(name)
end

env = Liquid::Environment.build { |e| e.file_system = MemoryFS.new(templates) }

LAYOUTS = {
  "full" => [ nil, 1 ],
  "half_horizontal" => [ "mashup--1Tx1B", 2 ],
  "half_vertical" => [ "mashup--1Lx1R", 2 ],
  "quadrant" => [ "mashup--2x2", 4 ]
}

%w[now_next tomorrow no_class].each do |mode|
  data = JSON.parse(File.read(File.join(fixtures, "#{mode}.json")))
  LAYOUTS.each do |size, (mashup, count)|
  { "" => "screen--2bit", "-portrait" => "screen--2bit screen--portrait", "-1bit" => "screen--1bit", "-4bit" => "screen--4bit", "-bwry" => "screen--color-4bwry" }.each do |suffix, screen_class|
    body = Liquid::Template.parse(shared + File.read(File.join(src, "#{size}.liquid")), environment: env).render(data)
    views = Array.new(count) { %(<div class="view view--#{size}">#{body}</div>) }.join
    inner = mashup ? %(<div class="mashup #{mashup}">#{views}</div>) : views
    html = <<~HTML
      <!DOCTYPE html><html><head><meta charset="utf-8">
      <link rel="stylesheet" href="https://trmnl.com/css/latest/plugins.css">
      <script src="https://trmnl.com/js/latest/plugins.js"></script>
      <style>body{margin:0}</style></head>
      <body class="environment trmnl"><div class="screen screen--og #{screen_class}">#{inner}</div></body></html>
    HTML
    File.write(File.join(out, "#{mode}-#{size}#{suffix}.html"), html)
  end
  end
end
puts "ok"
