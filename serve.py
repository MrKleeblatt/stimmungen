#!/usr/bin/env python3
"""Lokaler Entwicklungsserver mit automatischem Neuladen.

Liefert den Projektordner aus. In HTML-Seiten wird ein kleines Skript
eingefügt, das jede Sekunde nachfragt, ob sich eine Datei im Ordner
geändert hat, und die Seite dann neu lädt.

Aufruf: python3 serve.py [port]   (Standard: 8000)
"""
import http.server
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8000

RELOAD = b"""<script>
(()=>{let last=null;setInterval(async()=>{try{
const r=await fetch('/__mtime',{cache:'no-store'});const t=await r.text();
if(last!==null&&t!==last)location.reload();last=t}catch(e){}},1000)})();
</script>"""


def newest_mtime() -> str:
    m = 0.0
    for p in ROOT.rglob("*"):
        if p.is_file() and not p.name.startswith("."):
            m = max(m, p.stat().st_mtime)
    return repr(m)


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw):
        super().__init__(*a, directory=str(ROOT), **kw)

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_GET(self):
        path = self.path.split("?", 1)[0].split("#", 1)[0]
        if path == "/__mtime":
            return self._send(newest_mtime().encode(), "text/plain")
        if path.endswith("/"):
            path += "index.html"
        file = (ROOT / path.lstrip("/")).resolve()
        if file.suffix == ".html" and file.is_file() and ROOT in file.parents:
            html = file.read_bytes()
            i = html.lower().rfind(b"</body>")
            html = html[:i] + RELOAD + html[i:] if i >= 0 else html + RELOAD
            return self._send(html, "text/html; charset=utf-8")
        return super().do_GET()

    def _send(self, body: bytes, ctype: str):
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        if "/__mtime" not in (args[0] if args else ""):
            super().log_message(fmt, *args)


if __name__ == "__main__":
    os.chdir(ROOT)
    with http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler) as srv:
        print(f"http://127.0.0.1:{PORT}/  (Strg+C beendet)", flush=True)
        srv.serve_forever()
