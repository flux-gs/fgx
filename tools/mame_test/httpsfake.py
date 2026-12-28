#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""httpsfake.py -- both ends of the https tests that are not FGX's.

    httpsfake.py --make DIR             a root, a server's certificate signed by it, and FGX's
                                        /etc/ssl/roots with that root
    httpsfake.py --serve DIR --socket S --mcu cardmcud

--serve starts cardmcud for MAME's card (A2FPGA_TLS=S) and answers https on port 8443 and http on
8480 until MAME has gone.  Every file is made of its name, so sum(1) there and here agree.
    /plain/N    N bytes with a length         /chunked/N  in chunks
    /bare/N     neither: the session's end    /cut/N      half of it, and gone
    /moved/X    sent on to /X                 http: /to-https  sent on to https
"""
import argparse, hashlib, http.server, os, signal, ssl, subprocess, sys, threading

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import mkroots

NAME = "fgx.test"


def make(d):
    os.makedirs(d, exist_ok=True)
    def sh(*a):
        subprocess.run(a, cwd=d, check=True, capture_output=True)
    open(d + "/ext", "w").write("subjectAltName=DNS:%s\n" % NAME)
    sh("openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", "root.key", "-out", "root.pem", "-days", "3650",
       "-subj", "/O=FGX/CN=httpsfake root")
    sh("openssl", "req", "-newkey", "rsa:2048", "-nodes", "-keyout", "srv.key", "-out", "srv.csr", "-subj", "/O=FGX/CN=" + NAME)
    sh("openssl", "x509", "-req", "-in", "srv.csr", "-CA", "root.pem", "-CAkey", "root.key", "-set_serial", "7", "-days", "3600",
       "-extfile", "ext", "-out", "srv.pem")
    with open(d + "/sums", "w") as f:           # what sum(1) says there of each file
        for path in ("/plain/10", "/plain/100000", "/chunked/70000", "/bare/30000"):
            f.write("%s %d %d\n" % (path[1:], *bsd_sum(content(path, int(path.split("/")[2])))))
    open(d + "/roots", "wb").write(mkroots.the_file(mkroots.roots(open(d + "/root.pem").read())))


def content(path, n):
    out = b""
    k = 0
    while len(out) < n:
        out += hashlib.sha256(b"%d" % k).digest()
        k += 1
    return out[:n]


def bsd_sum(data):
    s = 0
    for b in data:
        s = ((s >> 1) + ((s & 1) << 15) + b) & 0xFFFF
    return s, (len(data) + 1023) // 1024


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_GET(self):
        how, _, rest = self.path.lstrip("/").partition("/")
        host = (self.headers.get("Host") or "").split(":")[0]
        self.close_connection = True
        if how in ("moved", "to-https"):
            self.send_response(302)
            self.send_header("Location", "/" + rest if how == "moved" else "https://%s:8443/plain/1000" % NAME)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        if how not in ("plain", "chunked", "bare", "cut") or not rest.isdigit():
            self.send_error(404)
            return
        data = content(self.path, int(rest))
        self.send_response(200)
        if how in ("plain", "cut"):
            self.send_header("Content-Length", str(len(data)))
        if how == "chunked":
            self.send_header("Transfer-Encoding", "chunked")
        self.end_headers()
        if how == "chunked":
            for i in range(0, len(data), 3001):
                part = data[i:i + 3001]
                self.wfile.write(b"%x;x=y\r\n%s\r\n" % (len(part), part))
            self.wfile.write(b"0\r\n\r\n")
        elif how == "cut":
            self.wfile.write(data[:len(data) // 2])
        else:
            self.wfile.write(data)

    def finish(self):
        super().finish()
        if isinstance(self.connection, ssl.SSLSocket) and not getattr(self, "path", "").startswith("/cut"):
            try:
                self.connection.unwrap()        # says that it is the end
            except OSError:
                pass

    def log_message(self, form, *args):
        print("httpsfake: %s %s" % ("https" if isinstance(self.connection, ssl.SSLSocket) else "http", form % args), flush=True)


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True

    def handle_error(self, request, client):
        print("httpsfake: %s" % sys.exc_info()[1], flush=True)


def serve(d, socket, mcu):
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(d + "/srv.pem", d + "/srv.key")
    secure = Server(("", 8443), Handler)
    secure.socket = context.wrap_socket(secure.socket, server_side=True, do_handshake_on_connect=False)
    for s in (secure, Server(("", 8480), Handler)):
        threading.Thread(target=s.serve_forever, daemon=True).start()
    card = subprocess.Popen([mcu, "-u", socket])
    signal.signal(signal.SIGTERM, lambda *_: card.terminate())
    return card.wait()


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--make")
    p.add_argument("--serve")
    p.add_argument("--socket")
    p.add_argument("--mcu")
    a = p.parse_args()
    if a.make:
        make(a.make)
    if a.serve:
        sys.exit(serve(a.serve, a.socket, a.mcu))
