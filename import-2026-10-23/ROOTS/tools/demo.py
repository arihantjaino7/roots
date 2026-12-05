#!/usr/bin/env python3
"""Start the connected ROOTS demo. Ctrl+C stops only services this launcher owns."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys
import time
import urllib.request
import webbrowser

PROJECT = Path(__file__).resolve().parents[1]
OUTER = PROJECT.parents[1]
RUNTIME = OUTER / '.tooling'
RUN = PROJECT / '.run'
children, logs = [], []

def healthy(url):
    try:
        with urllib.request.urlopen(url, timeout=2) as response:
            return json.load(response).get('status') == 'up'
    except Exception:
        return False

def spawn(command, folder, log, env=None):
    output = open(RUN / log, 'a')
    logs.append(output)
    child = subprocess.Popen(command, cwd=folder, stdout=output, stderr=subprocess.STDOUT, env=env)
    children.append(child)
    return child

def wait_service(url, child, seconds=35):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        if healthy(url):
            return
        if child.poll() is not None:
            raise RuntimeError('A service stopped. Check logs in ' + str(RUN))
        time.sleep(.4)
    raise RuntimeError('Service did not start. Check logs in ' + str(RUN))

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--open', action='store_true')
    args = parser.parse_args()
    RUN.mkdir(exist_ok=True)
    java = RUNTIME / 'java21/Contents/Home/bin/java'
    if not java.exists():
        java = shutil.which('java')
    python = RUNTIME / 'ai-venv/bin/python'
    if not python.exists():
        python = Path(sys.executable)
    jar = PROJECT / 'backend/target/roots-api-0.2.0.jar'
    if not jar.exists() or not (PROJECT / 'build/web/main.dart.js').exists():
        raise RuntimeError('Build files are missing. See README.md for build commands.')
    if not healthy('http://127.0.0.1:8001/health'):
        p = spawn([str(python), '-m', 'uvicorn', 'main:app', '--host', '127.0.0.1', '--port', '8001'], PROJECT / 'ai-service', 'ai.log')
        wait_service('http://127.0.0.1:8001/health', p)
    if not healthy('http://127.0.0.1:8080/api/health'):
        # The demo profile (fixed codes, seeded accounts) is opt-in and only for this local launcher.
        # Relaxed sign-in limits so a rehearsal plus a live demo (all from 127.0.0.1) never hits "too many requests".
        demo_limits = ['--roots.limits.start-per-ip-hour=1000', '--roots.limits.start-per-phone-hour=200', '--roots.limits.verify-per-ip-10min=1000']
        p = spawn([str(java), '-jar', str(jar), '--spring.profiles.active=demo', *demo_limits], PROJECT / 'backend', 'api.log')
        wait_service('http://127.0.0.1:8080/api/health', p)
    try:
        with urllib.request.urlopen('http://127.0.0.1:5174/', timeout=2) as response:
            if b'ROOTS' not in response.read():
                raise RuntimeError('Port 5174 is used by another app.')
    except OSError:
        spawn([sys.executable, '-m', 'http.server', '5174', '--bind', '127.0.0.1', '--directory', str(PROJECT / 'build/web')], PROJECT, 'web.log')
    print('\nROOTS is ready: http://127.0.0.1:5174\n')
    print('Farmer: 9876543210   code: 123456')
    print('Admin:  9000000001   code: 654321')
    print('Local demonstration. No SMS is sent. Keep this window open.')
    print('Ctrl+C stops services started by this launcher.\n', flush=True)
    if args.open:
        webbrowser.open('http://127.0.0.1:5174')
    while True:
        for child in children:
            if child.poll() is not None:
                raise RuntimeError('A demo service stopped. Check .run logs.')
        time.sleep(1)

if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print('\nStopping ROOTS…')
    except Exception as error:
        print(str(error), file=sys.stderr)
        sys.exit(1)
    finally:
        for child in reversed(children):
            child.terminate()
        for child in children:
            try:
                child.wait(timeout=8)
            except subprocess.TimeoutExpired:
                child.kill()
        for log in logs:
            log.close()
