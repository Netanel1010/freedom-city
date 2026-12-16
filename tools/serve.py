from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from functools import partial
from pathlib import Path
import sys
folder=Path(__file__).resolve().parents[1]/'release/site'
if not (folder/'index.html').exists(): raise SystemExit('Build the website first')
args=[x for x in sys.argv[1:] if x!='--open']
port=int(args[0]) if args else 8064
server=ThreadingHTTPServer(('127.0.0.1',port),partial(SimpleHTTPRequestHandler,directory=str(folder)))
print(f'http://127.0.0.1:{port}/',flush=True)
if '--open' in sys.argv:
    import webbrowser
    webbrowser.open(f'http://127.0.0.1:{port}/')
try: server.serve_forever()
except KeyboardInterrupt: pass
finally: server.server_close()
