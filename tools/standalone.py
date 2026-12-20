"""Bundle the Godot 4.3 Web export for local play in current Chromium."""
from base64 import b64encode
from gzip import compress
from pathlib import Path
import json

folder = Path("build")
html = (folder / "index.html").read_text()
for name in ("index.png","index.icon.png","index.apple-touch-icon.png"):
    data = b64encode((folder / name).read_bytes()).decode()
    html = html.replace('"'+name+'"','"data:image/png;base64,'+data+'"')

payload = {}
for suffix in ("wasm", "pck"):
    name = "index." + suffix
    payload[name] = b64encode(compress((folder/name).read_bytes(), 6, mtime=0)).decode()

loader = """
const assets = %s;
const originalFetch = window.fetch.bind(window);
window.fetch = async (url, options) => {
  const file = String(url).split('/').pop();
  if (!Object.hasOwn(assets, file)) return originalFetch(url, options);
  const bytes = Uint8Array.from(atob(assets[file]), c => c.charCodeAt(0));
  const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
  return new Response(stream, {headers:{'Content-Type':file.endsWith('.wasm')?'application/wasm':'application/octet-stream'}});
};
""" % payload
js = (folder/"index.js").read_text()
worklet = json.dumps((folder/"index.audio.worklet.js").read_text())
js = js.replace('`${loadPath}.audio.worklet.js`', "URL.createObjectURL(new Blob(["+worklet+"],{type:'text/javascript'}))")
html = html.replace('<script src="index.js"></script>', '<script>'+loader+js+'</script>')
(folder/"Last-Nerve.html").write_text(html)
