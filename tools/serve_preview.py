"""Serve the packaged ROOTS preview with Python's standard library."""
from __future__ import annotations

import argparse
import functools
import webbrowser
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--port', type=int, default=5173)
    parser.add_argument('--iphone', action='store_true', help='Open the Dynamic Island iPhone presentation.')
    parser.add_argument('--open', action='store_true', dest='open_browser', help='Open the preview in your browser.')
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    candidates = (root / 'preview', root / 'build' / 'web')
    preview = next((path for path in candidates if (path / 'index.html').is_file()), None)
    if preview is None:
        parser.error('No preview found. Extract the full handoff ZIP, or run flutter build web.')
    handler = functools.partial(SimpleHTTPRequestHandler, directory=str(preview))
    try:
        server = ThreadingHTTPServer(('127.0.0.1', args.port), handler)
    except OSError as error:
        parser.exit(1, f'Cannot start preview: {error}\nTry --port 5174 if this port is busy.\n')
    suffix = 'iphone-preview.html' if args.iphone else ''
    url = f'http://127.0.0.1:{server.server_port}/{suffix}'
    print(f'ROOTS preview: {url}', flush=True)
    print(f'Serving {preview}. Press Ctrl+C to stop.', flush=True)
    if args.open_browser:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == '__main__':
    main()
