from http.server import HTTPServer, BaseHTTPRequestHandler

class SimpleHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"Hello from Layer 1! Running on port 8000.\n")

if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8000), SimpleHandler).serve_forever()

