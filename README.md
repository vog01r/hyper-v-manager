# Hyper-V Manager

A professional web-based management interface for Hyper-V virtual machines. Built with Flask, PowerShell, and modern JavaScript.

## Features

- ✅ Create virtual machines with custom specifications
- ✅ List all VMs with real-time status
- ✅ Start/Stop virtual machines
- ✅ Delete virtual machines
- ✅ RESTful API architecture
- ✅ Modern, responsive UI
- ✅ Automatic refresh
- ✅ Comprehensive error handling

## Architecture

```
hyperv-manager/
├── backend/
│   ├── app.py                 # Flask REST API
│   ├── requirements.txt       # Python dependencies
│   └── powershell/
│       ├── create_vm.ps1      # Create VM (dynamic VHDX)
│       ├── get_vms.ps1        # List all VMs
│       ├── start_vm.ps1       # Start VM
│       ├── stop_vm.ps1        # Stop VM
│       └── remove_vm.ps1      # Remove VM
├── frontend/
│   ├── index.html             # UI
│   ├── css/style.css          # Styling
│   └── js/main.js             # JavaScript logic
└── README.md                  # Documentation
```

## Prerequisites

- **Windows 10/11 Pro** or **Windows Server** with Hyper-V enabled
- **Python 3.8+**
- **PowerShell 5.1+**
- **Administrator privileges**

## Installation

### 1. Enable Hyper-V

```powershell
# Via PowerShell (Administrator)
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
```

Restart your computer after enabling Hyper-V.

### 2. Configure PowerShell Execution Policy

```powershell
# Run as Administrator
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 3. Install Python Dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 4. Verify Virtual Switch

Ensure you have at least one virtual switch created:

```powershell
Get-VMSwitch
```

If none exist, create one:

```powershell
New-VMSwitch -Name "Default Switch" -SwitchType Internal
```

## Usage

### Start the Application

#### Option 1: Quick Start (PowerShell)

```powershell
.\start.ps1
```

#### Option 2: Manual Start

```bash
cd backend
python app.py
```

### Access the Web Interface

Open your browser and navigate to:

```
http://localhost:5000
```

## API Documentation

### Base URL

```
http://localhost:5000/api
```

### Endpoints

| Method | Endpoint                      | Description           | Body                                              |
|--------|-------------------------------|-----------------------|---------------------------------------------------|
| POST   | `/vms`                        | Create VM             | `{name, memoryMB, cpuCount, diskGB, switchName}` |
| GET    | `/vms`                        | List all VMs          | -                                                 |
| POST   | `/vms/{name}/start`           | Start VM              | -                                                 |
| POST   | `/vms/{name}/stop`            | Stop VM               | -                                                 |
| DELETE | `/vms/{name}`                 | Delete VM             | -                                                 |
| GET    | `/health`                     | Health check          | -                                                 |

### Example: Create VM

```bash
curl -X POST http://localhost:5000/api/vms \
  -H "Content-Type: application/json" \
  -d '{
    "name": "TestVM",
    "memoryMB": 2048,
    "cpuCount": 2,
    "diskGB": 40,
    "switchName": "Default Switch"
  }'
```

### Response Format

```json
{
  "success": true,
  "data": {
    "message": "Virtual machine 'TestVM' created successfully",
    "vmName": "TestVM"
  }
}
```

## Configuration

### Backend (`backend/app.py`)

- **Host**: `127.0.0.1` (localhost only for security)
- **Port**: `5000`
- **Script Timeout**: `60 seconds`
- **Debug Mode**: `True` (disable in production)

### Frontend (`frontend/js/main.js`)

- **API Base URL**: `http://localhost:5000/api`
- **Auto-refresh Interval**: `30 seconds`
- **Message Timeout**: `5 seconds`

## Security Features

- ✅ Input validation (VM name, memory, CPU, disk)
- ✅ Parameter sanitization
- ✅ Script execution timeout
- ✅ XSS protection (HTML escaping)
- ✅ CORS configuration
- ✅ Error handling and logging
- ✅ PowerShell strict mode

## Development

### Project Structure

```
├── backend/                    # Python Flask API
│   ├── app.py                 # Main API application
│   ├── requirements.txt       # Python packages
│   └── powershell/            # PowerShell scripts
│       └── *.ps1              # VM management scripts
├── frontend/                   # Web interface
│   ├── index.html             # Main HTML
│   ├── css/                   # Stylesheets
│   └── js/                    # JavaScript
└── start.ps1                  # Quick start script
```

### Code Quality

- **PowerShell**: Follows best practices with strict mode, comprehensive error handling, and documentation
- **Python**: Type hints, logging, validation, and professional structure
- **JavaScript**: Modern ES6+, JSDoc comments, modular architecture

## Troubleshooting

### Hyper-V Not Found

```powershell
# Verify Hyper-V is installed
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V
```

### Execution Policy Error

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Virtual Switch Not Found

```powershell
# List available switches
Get-VMSwitch

# Create a new switch if needed
New-VMSwitch -Name "Default Switch" -SwitchType Internal
```

### Port 5000 Already in Use

Change the port in `backend/app.py`:

```python
app.run(host='127.0.0.1', port=5001)
```

And update `frontend/js/main.js`:

```javascript
const CONFIG = {
    API_BASE_URL: 'http://localhost:5001/api',
    ...
};
```

## Production Deployment

For production use, consider:

1. **Disable Debug Mode**
   ```python
   app.run(debug=False, ...)
   ```

2. **Use HTTPS**
   - Configure SSL certificates
   - Use reverse proxy (nginx, IIS)

3. **Authentication**
   - Implement JWT or session-based auth
   - Add user management

4. **Restrict CORS**
   ```python
   CORS(app, resources={r"/*": {"origins": "https://yourdomain.com"}})
   ```

5. **Logging**
   - Configure production logging
   - Use log rotation

6. **Rate Limiting**
   - Implement request throttling
   - Add API quotas

## Technologies

- **Backend**: Python 3, Flask, Flask-CORS
- **Frontend**: HTML5, CSS3, JavaScript ES6+
- **Automation**: PowerShell 5.1+, Hyper-V
- **API**: RESTful JSON

## License

This project is provided as-is for educational and professional use.

## Contributing

Contributions are welcome! Please ensure:

- Code follows existing style and standards
- All scripts include proper error handling
- Documentation is updated
- Tests pass (if applicable)

## Support

For issues, questions, or contributions, please open an issue on the repository.

---

**Built with ❤️ for Hyper-V administrators**
