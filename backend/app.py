from flask import Flask, jsonify, send_from_directory
import subprocess
import json
import os

app = Flask(__name__, static_folder='../frontend', static_url_path='/')

@app.route('/')
def index():
    return send_from_directory('../frontend', 'index.html')

@app.route('/vms')
def vms():
    result = subprocess.run(['powershell', '-ExecutionPolicy', 'Bypass', '-File', 'backend/powershell/get_vms.ps1'],
                          cwd=r'C:\hyperv-manager', capture_output=True, text=True)
    data = result.stdout.strip()
    return jsonify(json.loads(data) if data else [])

@app.route('/create', methods=['POST'])
def create():
    subprocess.run(['powershell', '-ExecutionPolicy', 'Bypass', '-File', 'backend/powershell/create_vm.ps1'],
                  cwd=r'C:\hyperv-manager')
    return jsonify({"status": "ok"})

@app.route('/start/<name>', methods=['POST'])
def start(name):
    subprocess.run(['powershell', '-ExecutionPolicy', 'Bypass', '-File', 'backend/powershell/start_vm.ps1', '-VMName', name],
                  cwd=r'C:\hyperv-manager')
    return jsonify({"status": "started"})

@app.route('/stop/<name>', methods=['POST'])
def stop(name):
    subprocess.run(['powershell', '-ExecutionPolicy', 'Bypass', '-File', 'backend/powershell/stop_vm.ps1', '-VMName', name],
                  cwd=r'C:\hyperv-manager')
    return jsonify({"status": "stopped"})

@app.route('/delete/<name>', methods=['DELETE'])
def delete(name):
    subprocess.run(['powershell', '-ExecutionPolicy', 'Bypass', '-File', 'backend/powershell/remove_vm.ps1', '-VMName', name],
                  cwd=r'C:\hyperv-manager')
    return jsonify({"status": "deleted"})

if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5000, debug=True)