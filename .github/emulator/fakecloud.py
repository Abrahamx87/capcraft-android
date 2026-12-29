"""Una nube de mentira: contesta como GitHub lo que Exynos le pregunta, con los archivos en memoria."""
import base64
import datetime
import hashlib
import json
import re
import threading
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = 8099


def sha(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


class Cloud:
    def __init__(self):
        self.files = {}
        self.dates = {}
        self.puts = []
        self.pieces = []
        cloud = self

        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *a):
                pass

            def reply(self, code, body, kind="application/json"):
                body = body if isinstance(body, bytes) else json.dumps(body).encode()
                self.send_response(code)
                self.send_header("Content-Type", kind)
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)

            def parts(self):
                url = urllib.parse.urlparse(self.path)
                return urllib.parse.unquote("/".join(url.path.split("/")[4:])), urllib.parse.parse_qs(url.query)

            def do_GET(self):
                what, query = self.parts()
                # los servidores de archivos de GitHub: la dirección que da cada carpeta, en pedazos
                if self.path.startswith("/raw/"):
                    data = cloud.files.get(urllib.parse.unquote(urllib.parse.urlparse(self.path).path[len("/raw/"):]))
                    if data is None:
                        return self.reply(404, {"message": "Not Found"})
                    asked = re.match(r"bytes=(\d+)-(\d+)$", self.headers.get("Range") or "")
                    if not asked:
                        return self.reply(200, data, "application/octet-stream")
                    cloud.pieces.append(self.path)
                    return self.reply(206, data[int(asked[1]):int(asked[2]) + 1], "application/octet-stream")
                if what.startswith("git/trees/"):
                    return self.reply(200, {"tree": [{"path": p, "type": "blob", "sha": sha(d), "size": len(d)} for p, d in cloud.files.items()]})
                if what == "commits":
                    return self.reply(200, [{"commit": {"committer": {"date": cloud.dates.get(query["path"][0], "2026-12-20T18:00:00Z")}}}])
                path = what.removeprefix("contents/")
                if path in cloud.files:
                    return self.reply(200, cloud.files[path], "application/octet-stream")
                inside = [p for p in cloud.files if p.rsplit("/", 1)[0] == path]
                if inside:
                    host = self.headers["Host"]
                    return self.reply(200, [{"path": p, "type": "file", "download_url": f"http://{host}/raw/{urllib.parse.quote(p)}?token=x"} for p in inside])
                self.reply(404, {"message": "Not Found"})

            def do_PUT(self):
                path = self.parts()[0].removeprefix("contents/")
                body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
                old = cloud.files.get(path)
                if old is not None and body.get("sha") != sha(old):
                    return self.reply(409, {"message": "sha does not match"})
                cloud.put(path, base64.b64decode(body["content"]))
                cloud.puts.append(path)
                self.reply(201, {"content": {"sha": sha(cloud.files[path])}})

        self.server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def put(self, path, data):
        self.files[path] = data if isinstance(data, bytes) else data.encode()
        self.dates[path] = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
