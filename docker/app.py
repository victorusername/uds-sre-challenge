import os
import time
import signal
import sys
from flask import Flask, jsonify

app = Flask(__name__)

# Requisitos: Porta e Versão via Variáveis de Ambiente
PORT = int(os.environ.get('PORT', 8080))
APP_VERSION = os.environ.get('APP_VERSION', '1.0.0-estudo')

@app.route('/health')
def health():
    return jsonify({"status": "UP"}), 200

@app.route('/info')
def info():
    return jsonify({
        "version": APP_VERSION,
        "hostname": os.uname()[1],
        "timestamp_utc": time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())
    }), 200

# Requisito: Shutdown gracioso (SIGTERM/SIGINT) com log
def handle_shutdown(sig, frame):
    print(f"[SHUTDOWN] Sinal {sig} recebido. Encerrando em até 10s...")
    # O time.sleep simula o encerramento de conexões
    time.sleep(2)
    print("[SHUTDOWN] Aplicação encerrada com sucesso.")
    sys.exit(0)

signal.signal(signal.SIGTERM, handle_shutdown)
signal.signal(signal.SIGINT, handle_shutdown)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=PORT)