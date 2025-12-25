from flask import Flask, jsonify
import time
import math
import logging
import signal
import sys
from pythonjsonlogger import jsonlogger
from ddtrace import patch_all

# Patch all supported libraries for Datadog APM
patch_all()

# Configure JSON Logging
logger = logging.getLogger()
logHandler = logging.StreamHandler()
formatter = jsonlogger.JsonFormatter(
    "%(asctime)s %(levelname)s %(name)s %(message)s"
)
logHandler.setFormatter(formatter)
logger.addHandler(logHandler)
logger.setLevel(logging.INFO)

app = Flask(__name__)

@app.route('/')
def hello():
    logger.info("Root endpoint called")
    return "Hello, World! This is a scalable microservice."

@app.route('/health/live')
def health_live():
    return jsonify({"status": "alive"}), 200

@app.route('/health/ready')
def health_ready():
    return jsonify({"status": "ready"}), 200

@app.route('/load')
def load():
    # Simulate CPU load to trigger HPA
    logger.info("Load endpoint called, generating CPU load")
    start_time = time.time()
    # Run a busy loop for 0.5 seconds
    while time.time() - start_time < 0.5:
        _ = math.sqrt(64 * 64 * 64 * 64 * 64)
    return "Load generated!"

def graceful_shutdown(signum, frame):
    logger.info("Received termination signal", extra={"signal": signum})
    # Perform cleanup here if needed
    sys.exit(0)

signal.signal(signal.SIGTERM, graceful_shutdown)
signal.signal(signal.SIGINT, graceful_shutdown)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
