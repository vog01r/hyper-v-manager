from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
import subprocess
import json
import os

app = Flask(__name__, static_folder='../frontend', static_url_path='')
CORS(app)  # Enable CORS for frontend

# Get the directory where PowerShell scripts are located
POWERSHELL_DIR = os.path.join(os.path.dirname(__file__), 'powershell')

def run_powershell_script(script_name, *args):
    """Execute a PowerShell script and return the result."""
    script_path = os.path.join(POWERSHELL_DIR, script_name)
    
    # Build PowerShell command
    # Use -ExecutionPolicy Bypass to avoid execution policy issues
    # Use -File to execute the script file
    # Pass arguments as parameters
    cmd = [
        'powershell.exe',
        '-ExecutionPolicy', 'Bypass',
        '-File', script_path
    ] + list(args)
    
    try:
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=60
        )
        
        if result.returncode != 0:
            return {
                'success': False,
                'error': result.stderr or 'Unknown error occurred'
            }
        
        # Try to parse JSON output if available
        output = result.stdout.strip()
        if output:
            try:
                return {
                    'success': True,
                    'data': json.loads(output)
                }
            except json.JSONDecodeError:
                return {
                    'success': True,
                    'data': output
                }
        else:
            return {
                'success': True,
                'data': None
            }
            
    except subprocess.TimeoutExpired:
        return {
            'success': False,
            'error': 'Script execution timeout'
        }
    except Exception as e:
        return {
            'success': False,
            'error': str(e)
        }

@app.route('/create_vm', methods=['POST'])
def create_vm():
    """Create a new virtual machine."""
    data = request.json
    
    # Validate required fields
    required_fields = ['name', 'memoryMB', 'cpuCount', 'diskGB', 'switchName']
    for field in required_fields:
        if field not in data:
            return jsonify({
                'success': False,
                'error': f'Missing required field: {field}'
            }), 400
    
    # Call PowerShell script with parameters
    result = run_powershell_script(
        'create_vm.ps1',
        data['name'],
        str(data['memoryMB']),
        str(data['cpuCount']),
        str(data['diskGB']),
        data['switchName']
    )
    
    if result['success']:
        return jsonify(result), 200
    else:
        return jsonify(result), 500

@app.route('/vms', methods=['GET'])
def get_vms():
    """Get list of all virtual machines."""
    result = run_powershell_script('get_vms.ps1')
    
    if result['success']:
        return jsonify(result), 200
    else:
        return jsonify(result), 500

@app.route('/start_vm', methods=['POST'])
def start_vm():
    """Start a virtual machine."""
    data = request.json
    
    if 'name' not in data:
        return jsonify({
            'success': False,
            'error': 'Missing required field: name'
        }), 400
    
    result = run_powershell_script('start_vm.ps1', data['name'])
    
    if result['success']:
        return jsonify(result), 200
    else:
        return jsonify(result), 500

@app.route('/stop_vm', methods=['POST'])
def stop_vm():
    """Stop a virtual machine."""
    data = request.json
    
    if 'name' not in data:
        return jsonify({
            'success': False,
            'error': 'Missing required field: name'
        }), 400
    
    result = run_powershell_script('stop_vm.ps1', data['name'])
    
    if result['success']:
        return jsonify(result), 200
    else:
        return jsonify(result), 500

@app.route('/remove_vm', methods=['POST'])
def remove_vm():
    """Remove a virtual machine."""
    data = request.json
    
    if 'name' not in data:
        return jsonify({
            'success': False,
            'error': 'Missing required field: name'
        }), 400
    
    result = run_powershell_script('remove_vm.ps1', data['name'])
    
    if result['success']:
        return jsonify(result), 200
    else:
        return jsonify(result), 500

@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint."""
    return jsonify({'status': 'ok'}), 200

@app.route('/')
def index():
    """Serve the frontend index.html."""
    return send_from_directory('../frontend', 'index.html')

@app.route('/<path:path>')
def serve_static(path):
    """Serve static files from frontend directory."""
    return send_from_directory('../frontend', path)

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)

