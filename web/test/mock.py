# Servidor de prueba: sirve la página (web/) y imita la API de contenidos de GitHub sobre /tmp/mock.
import base64, hashlib, json, os, sys, urllib.parse
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler

WEB = sys.argv[1]
DATA = sys.argv[2]
SAVES = []

def sha(b): return hashlib.sha1(b).hexdigest()

class H(SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=WEB, **k)
    def log_message(self, *a): pass
    def send_json(self, code, obj):
        b = json.dumps(obj).encode()
        self.send_response(code); self.send_header('Content-Type', 'application/json'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def route(self):
        u = urllib.parse.urlparse(self.path)
        parts = u.path.split('/')
        if len(parts) >= 4 and parts[1] == 'repos':
            if self.headers.get('Authorization') != 'Bearer prueba': return self.send_json(401, {'message': 'Bad credentials'})
            rest = parts[4:]
            if not rest: return self.send_json(200, {'full_name': f'{parts[2]}/{parts[3]}', 'permissions': {'push': True}})
            if rest[0] == 'contents': return urllib.parse.unquote('/'.join(rest[1:]))
        return None
    def do_GET(self):
        p = self.route()
        if p is None:
            if self.path.startswith('/repos/'): return
            return super().do_GET()
        if not isinstance(p, str): return
        full = os.path.join(DATA, p)
        if os.path.isdir(full):
            return self.send_json(200, [{'name': n, 'path': f'{p}/{n}', 'type': 'dir' if os.path.isdir(os.path.join(full, n)) else 'file'} for n in sorted(os.listdir(full))])
        if not os.path.isfile(full): return self.send_json(404, {'message': 'Not Found'})
        b = open(full, 'rb').read()
        if 'raw' in (self.headers.get('Accept') or ''):
            self.send_response(200); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b); return
        self.send_json(200, {'name': os.path.basename(full), 'path': p, 'sha': sha(b), 'size': len(b), 'content': base64.encodebytes(b).decode()})
    def do_PUT(self):
        p = self.route()
        if not isinstance(p, str): return
        body = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        full = os.path.join(DATA, p)
        old = open(full, 'rb').read() if os.path.isfile(full) else None
        if old is not None and body.get('sha') != sha(old): return self.send_json(409, {'message': 'does not match'})
        b = base64.b64decode(body['content'])
        open(full, 'wb').write(b)
        return self.send_json(200, {'content': {'sha': sha(b), 'path': p}})

ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
