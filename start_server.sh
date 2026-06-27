#!/bin/sh
cd "$(dirname "$0")"
PORT=17866
CERT=/etc/letsencrypt/live/narnialab.duckdns.org/fullchain.pem
KEY=/etc/letsencrypt/live/narnialab.duckdns.org/privkey.pem
if [ -f server.pid ]; then kill $(cat server.pid) 2>/dev/null; rm -f server.pid; fi
lsof -t -i:$PORT 2>/dev/null | xargs kill -9 2>/dev/null || true
nohup python3 -c "
import ssl, os
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
class H(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin','*'); super().end_headers()
    def log_message(self,*a): pass
os.chdir('$(pwd)')
srv = ThreadingHTTPServer(('0.0.0.0',$PORT),H)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain('$CERT','$KEY')
srv.socket = ctx.wrap_socket(srv.socket,server_side=True)
print('serving',flush=True); srv.serve_forever()
" > server.log 2>&1 &
echo $! > server.pid; sleep 1
echo "https://narnialab.duckdns.org:$PORT"
