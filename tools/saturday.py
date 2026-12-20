"""Build the self-contained Saturday Morning demo beside the main Pages game."""
from base64 import b64encode
from pathlib import Path

root = Path(__file__).resolve().parents[1]
demo = root / "saturday"
html = (demo / "index.html").read_text()
script = (demo / "game.js").read_text()
html = html.replace('<script src="game.js"></script>', f"<script>{script}</script>")
for name, mime in [("home.png", "image/png"), ("TitanOne-Regular.ttf", "font/ttf")]:
    payload = b64encode((root / "art" / name).read_bytes()).decode()
    html = html.replace("../art/" + name, f"data:{mime};base64,{payload}")
out = root / "build" / "saturday"
out.mkdir(parents=True, exist_ok=True)
(out / "index.html").write_text(html)
