#!/usr/bin/env python3
"""Desenha as pecas 3D dos cenarios no Chrome (sem janela) e salva em PNG transparente, 2x.
Uso: tools/cenarios3d/gerar.py TEMA PASTA [peca peca ...]"""
import functools, http.server, os, re, subprocess, sys, tempfile, threading
AQUI = os.path.dirname(os.path.abspath(__file__))
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
def main():
    tema, pasta, pecas = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3:]
    src = open(f"{AQUI}/{tema}.js").read()
    tam = {m[0]: (int(m[1]), int(m[2])) for m in re.findall(r"^  (\w+): \{ w: (\d+), h: (\d+)", src, re.M)}
    os.makedirs(pasta, exist_ok=True)
    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(H, directory=AQUI))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    for p in pecas or tam:
        w, h = tam[p]
        for tentativa in range(3):   # as vezes o Chrome trava ao abrir: tenta de novo
            with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) if sys.version_info >= (3, 10) else tempfile.TemporaryDirectory() as perfil:
                try:
                    r = subprocess.run([CHROME, "--headless=new", f"--user-data-dir={perfil}", "--no-first-run", "--use-angle=metal", "--enable-unsafe-swiftshader",
                        "--default-background-color=00000000", "--force-device-scale-factor=2", f"--window-size={w},{h}", "--hide-scrollbars", "--virtual-time-budget=20000",
                        "--enable-logging=stderr", "--v=0", f"--screenshot={pasta}/{p}.png", f"http://127.0.0.1:{srv.server_port}/index.html?tema={tema}&peca={p}"], capture_output=True, text=True, timeout=60)
                    break
                except subprocess.TimeoutExpired:
                    if tentativa == 2:
                        raise
        erros = [l for l in r.stderr.splitlines() if "CONSOLE" in l and ("rror" in l)]
        print(p, "ok" if os.path.exists(f"{pasta}/{p}.png") else "FALHOU", *erros[:3])
main()
