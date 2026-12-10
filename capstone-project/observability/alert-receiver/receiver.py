#!/usr/bin/env python3
"""Receptor webhook minimo para alertas de Alertmanager (laboratorio).

Escucha POST /alert y deja una linea legible por alerta en stdout
(visible con `docker compose logs alert-receiver` y en Loki).
Solo usa la libreria estandar de Python.
"""

import json
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Handler(BaseHTTPRequestHandler):
    def _reply(self, code, payload):
        body = json.dumps(payload).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self._reply(200, {"status": "ok"})
        else:
            self._reply(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length) if length else b""
        try:
            payload = json.loads(raw.decode() or "{}")
        except (ValueError, UnicodeDecodeError):
            print("ALERT-INVALID payload no es JSON valido", flush=True)
            self._reply(400, {"error": "invalid json"})
            return

        status = str(payload.get("status", "unknown")).upper()
        now = datetime.now(timezone.utc).isoformat(timespec="seconds")
        alerts = payload.get("alerts", [])
        if not alerts:
            print(f"[{now}] ALERT {status} (sin alertas en el payload)", flush=True)
        for alert in alerts:
            labels = alert.get("labels", {})
            annotations = alert.get("annotations", {})
            print(
                f"[{now}] ALERT {status} "
                f"{labels.get('alertname', '?')} "
                f"instance={labels.get('instance', '?')} "
                f"severity={labels.get('severity', '?')} "
                f"summary=\"{annotations.get('summary', '')}\" "
                f"startsAt={alert.get('startsAt', '?')}",
                flush=True,
            )
        self._reply(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        pass  # logs propios por stdout, no el acceso HTTP por stderr


if __name__ == "__main__":
    print("alert-receiver escuchando en 0.0.0.0:8080 (POST /alert)", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
