from datetime import datetime, timezone
import os
import socket

from fastapi import FastAPI
from fastapi.responses import HTMLResponse

app = FastAPI(title="CCD Kubernetes Diagnostic Service", version="1.0.0")


@app.get("/health")
def health():
    return {"status": "ok", "pod": socket.gethostname()}


@app.get("/info")
def info():
    return {
        "service": "ccd-week11-k8s-app",
        "pod_hostname": socket.gethostname(),
        "environment": os.getenv("APP_ENV", "kubernetes"),
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


@app.get("/", response_class=HTMLResponse)
def home():
    pod = socket.gethostname()
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>CCD Week 11 · Kubernetes Pod</title>
</head>
<body style="font-family: sans-serif; background: #0b0f19; color: #f8fafc; padding: 40px;">
  <h1>CCD Week 11 · Containerized Microservice</h1>
  <p>Served by Pod Hostname: <strong style="color:#4ade80;">{pod}</strong></p>
  <p>Refresh to see Kubernetes LoadBalancer distribute requests across replicas!</p>
</body>
</html>"""
