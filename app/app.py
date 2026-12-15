from http.server import BaseHTTPRequestHandler, HTTPServer
import os

VERSION = os.environ.get("APP_VERSION", "v1.0")


class H(BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"ok" if self.path == "/healthz" else f"hello from app {VERSION}".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


HTTPServer(("0.0.0.0", 8000), H).serve_forever()
