"""
Hyper-V Manager API

A Flask-based REST API for managing Hyper-V virtual machines.
Provides endpoints for creating, listing, starting, stopping, and removing VMs.
"""

from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
import subprocess
import json
import os
import logging
import re
from functools import wraps

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize Flask app
app = Flask(__name__, static_folder='../frontend', static_url_path='')

# Configure CORS with specific origin in production
CORS(app, resources={r"/*": {"origins": "*"}})  # TODO: Restrict in production

# Configuration
POWERSHELL_DIR = os.path.join(os.path.dirname(__file__), 'powershell')
SCRIPT_TIMEOUT = 60  # seconds
MAX_VM_NAME_LENGTH = 64
MAX_MEMORY_MB = 1048576  # 1TB
MAX_CPU_COUNT = 240
MAX_DISK_GB = 64000  # 64TB


def validate_vm_name(name):
    """
    Validate VM name format.
    
    Args:
        name: VM name to validate
        
    Returns:
        tuple: (is_valid, error_message)
    """
    if not name or not isinstance(name, str):
        return False, "VM name is required and must be a string"
    
    if len(name) > MAX_VM_NAME_LENGTH:
        return False, f"VM name exceeds maximum length of {MAX_VM_NAME_LENGTH} characters"
    
    if not re.match(r'^[a-zA-Z0-9_\-\.]+$', name):
        return False, "VM name contains invalid characters. Use only alphanumeric, underscore, hyphen, and period"
    
    return True, None


def validate_integer_param(value, name, min_val, max_val):
    """
    Validate integer parameter.
    
    Args:
        value: Value to validate
        name: Parameter name for error messages
        min_val: Minimum allowed value
        max_val: Maximum allowed value
        
    Returns:
        tuple: (is_valid, error_message, parsed_value)
    """
    try:
        parsed = int(value)
        if parsed < min_val or parsed > max_val:
            return False, f"{name} must be between {min_val} and {max_val}", None
        return True, None, parsed
    except (ValueError, TypeError):
        return False, f"{name} must be a valid integer", None


def handle_errors(f):
    """Decorator for consistent error handling across endpoints."""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        try:
            return f(*args, **kwargs)
        except Exception as e:
            logger.error(f"Unexpected error in {f.__name__}: {str(e)}", exc_info=True)
            return jsonify({
                'success': False,
                'error': 'Internal server error'
            }), 500
    return decorated_function


def run_powershell_script(script_name, *args):
    """
    Execute a PowerShell script and return the result.
    
    Args:
        script_name: Name of the PowerShell script file
        *args: Arguments to pass to the script
        
    Returns:
        dict: Result dictionary with 'success' and 'data' or 'error' keys
    """
    script_path = os.path.join(POWERSHELL_DIR, script_name)
    
    # Verify script exists
    if not os.path.isfile(script_path):
        logger.error(f"PowerShell script not found: {script_path}")
        return {
            'success': False,
            'error': 'Script not found'
        }
    
    # Build PowerShell command
    cmd = [
        'powershell.exe',
        '-ExecutionPolicy', 'Bypass',
        '-NoProfile',
        '-NonInteractive',
        '-File', script_path
    ] + [str(arg) for arg in args]
    
    try:
        logger.info(f"Executing: {script_name} with {len(args)} arguments")
        
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=SCRIPT_TIMEOUT,
            creationflags=subprocess.CREATE_NO_WINDOW if os.name == 'nt' else 0
        )
        
        if result.returncode != 0:
            error_msg = result.stderr.strip() or 'Unknown error occurred'
            logger.error(f"Script {script_name} failed: {error_msg}")
            return {
                'success': False,
                'error': error_msg
            }
        
        # Parse JSON output
        output = result.stdout.strip()
        if output:
            try:
                return {
                    'success': True,
                    'data': json.loads(output)
                }
            except json.JSONDecodeError as e:
                logger.error(f"Failed to parse JSON from {script_name}: {e}")
                return {
                    'success': True,
                    'data': output
                }
        
        return {
            'success': True,
            'data': None
        }
            
    except subprocess.TimeoutExpired:
        logger.error(f"Script {script_name} timed out after {SCRIPT_TIMEOUT} seconds")
        return {
            'success': False,
            'error': f'Script execution timeout ({SCRIPT_TIMEOUT}s)'
        }
    except Exception as e:
        logger.error(f"Error executing {script_name}: {str(e)}", exc_info=True)
        return {
            'success': False,
            'error': str(e)
        }


@app.route('/api/vms', methods=['POST'])
@handle_errors
def create_vm():
    """Create a new virtual machine."""
    if not request.is_json:
        return jsonify({
            'success': False,
            'error': 'Content-Type must be application/json'
        }), 400
    
    data = request.get_json()
    
    # Validate VM name
    name = data.get('name', '')
    is_valid, error_msg = validate_vm_name(name)
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    # Validate memory
    is_valid, error_msg, memory_mb = validate_integer_param(
        data.get('memoryMB'), 'Memory', 512, MAX_MEMORY_MB
    )
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    # Validate CPU count
    is_valid, error_msg, cpu_count = validate_integer_param(
        data.get('cpuCount'), 'CPU count', 1, MAX_CPU_COUNT
    )
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    # Validate disk size
    is_valid, error_msg, disk_gb = validate_integer_param(
        data.get('diskGB'), 'Disk size', 1, MAX_DISK_GB
    )
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    # Validate switch name
    switch_name = data.get('switchName', '').strip()
    if not switch_name:
        return jsonify({
            'success': False,
            'error': 'Switch name is required'
        }), 400
    
    # Execute PowerShell script
    result = run_powershell_script(
        'create_vm.ps1',
        name,
        memory_mb,
        cpu_count,
        disk_gb,
        switch_name
    )
    
    status_code = 200 if result['success'] else 500
    return jsonify(result), status_code


@app.route('/api/vms', methods=['GET'])
@handle_errors
def get_vms():
    """Get list of all virtual machines."""
    result = run_powershell_script('get_vms.ps1')
    status_code = 200 if result['success'] else 500
    return jsonify(result), status_code


@app.route('/api/vms/<vm_name>/start', methods=['POST'])
@handle_errors
def start_vm(vm_name):
    """Start a virtual machine."""
    is_valid, error_msg = validate_vm_name(vm_name)
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    result = run_powershell_script('start_vm.ps1', vm_name)
    status_code = 200 if result['success'] else 500
    return jsonify(result), status_code


@app.route('/api/vms/<vm_name>/stop', methods=['POST'])
@handle_errors
def stop_vm(vm_name):
    """Stop a virtual machine."""
    is_valid, error_msg = validate_vm_name(vm_name)
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    result = run_powershell_script('stop_vm.ps1', vm_name)
    status_code = 200 if result['success'] else 500
    return jsonify(result), status_code


@app.route('/api/vms/<vm_name>', methods=['DELETE'])
@handle_errors
def remove_vm(vm_name):
    """Remove a virtual machine."""
    is_valid, error_msg = validate_vm_name(vm_name)
    if not is_valid:
        return jsonify({'success': False, 'error': error_msg}), 400
    
    result = run_powershell_script('remove_vm.ps1', vm_name)
    status_code = 200 if result['success'] else 500
    return jsonify(result), status_code


@app.route('/api/health', methods=['GET'])
def health():
    """Health check endpoint."""
    return jsonify({
        'status': 'healthy',
        'service': 'hyperv-manager-api',
        'version': '1.0.0'
    }), 200


@app.route('/')
def index():
    """Serve the frontend index.html."""
    return send_from_directory(app.static_folder, 'index.html')


@app.route('/<path:path>')
def serve_static(path):
    """Serve static files from frontend directory."""
    try:
        return send_from_directory(app.static_folder, path)
    except Exception:
        return send_from_directory(app.static_folder, 'index.html')


@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors."""
    return jsonify({
        'success': False,
        'error': 'Resource not found'
    }), 404


@app.errorhandler(405)
def method_not_allowed(error):
    """Handle 405 errors."""
    return jsonify({
        'success': False,
        'error': 'Method not allowed'
    }), 405


if __name__ == '__main__':
    logger.info("Starting Hyper-V Manager API server...")
    app.run(
        debug=True,
        host='127.0.0.1',  # Use localhost for security
        port=5000,
        threaded=True
    )

