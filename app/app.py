import os
from flask import Flask, jsonify
from prometheus_client import Counter, generate_latest
app = Flask(__name__)
VERSION = os.getenv('APP_VERSION', '1.0.0')
REQUESTS = Counter('http_requests_total', 'HTTP requests', ['path'])
@app.before_request
def count():
    from flask import request
    REQUESTS.labels(path=request.path).inc()
@app.get('/')
def index():
    return jsonify(service='blue-green-demo', version=VERSION, status='ok')
@app.get('/health')
def health():
    if os.getenv('HEALTH_FAIL', 'false').lower() == 'true':
        return jsonify(status='unhealthy'), 503
    return jsonify(status='healthy', version=VERSION)
@app.get('/metrics')
def metrics():
    return generate_latest(), 200, {'Content-Type': 'text/plain; version=0.0.4'}
