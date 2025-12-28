Write-Host "Installation des dépendances..." -ForegroundColor Green

$ErrorActionPreference = "Continue"

# Try with python first
Write-Host "Tentative avec python..." -ForegroundColor Yellow
$pythonResult = python -m pip install -r requirements.txt 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Installation réussie avec python" -ForegroundColor Green
} else {
    Write-Host "❌ Échec avec python, tentative avec py..." -ForegroundColor Yellow
    $pyResult = py -m pip install -r requirements.txt 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Installation réussie avec py" -ForegroundColor Green
    } else {
        Write-Host "❌ Échec de l'installation des dépendances" -ForegroundColor Red
        Write-Host "Erreur python: $pythonResult" -ForegroundColor Red
        Write-Host "Erreur py: $pyResult" -ForegroundColor Red
        exit 1
    }
}

# Verify installation
Write-Host "`nVérification de l'installation..." -ForegroundColor Green
try {
    python -c "import flask_socketio; print('✅ flask-socketio installé')" 2>$null
    if ($LASTEXITCODE -ne 0) {
        py -c "import flask_socketio; print('✅ flask-socketio installé')" 2>$null
    }
} catch {
    Write-Host "⚠️ Impossible de vérifier l'installation" -ForegroundColor Yellow
}

Write-Host "`nInstallation terminée!" -ForegroundColor Green

