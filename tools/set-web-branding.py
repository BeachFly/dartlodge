import json
import re
from pathlib import Path


WEB_DIR = Path(__file__).resolve().parent.parent / "web"
manifest_path = WEB_DIR / "manifest.json"
index_path = WEB_DIR / "index.html"

manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
index_html = index_path.read_text(encoding="utf-8")
index_html, title_count = re.subn(
    r"<title>.*?</title>",
    "<title>Double Bull</title>",
    index_html,
    count=1,
    flags=re.IGNORECASE | re.DOTALL,
)
if title_count != 1:
    raise SystemExit(f"Could not set the web title in {index_path}.")

index_html, apple_title_count = re.subn(
    r'(<meta\s+name="apple-mobile-web-app-title"\s+content=")[^"]*(")',
    r"\1Double Bull\2",
    index_html,
    count=1,
    flags=re.IGNORECASE,
)
if apple_title_count != 1:
    raise SystemExit(f"Could not set the iOS web app title in {index_path}.")

manifest["name"] = "Double Bull"
manifest["short_name"] = "Double Bull"
manifest["description"] = "Offline darts scoring and statistics."
manifest_path.write_text(
    json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
    encoding="utf-8",
)
index_path.write_text(index_html, encoding="utf-8")
