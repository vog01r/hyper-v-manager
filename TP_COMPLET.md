# TP - Gestionnaire de Machines Virtuelles Hyper-V

## 🎯 Objectif du TP

Réaliser une application complète permettant de créer, lister, démarrer, arrêter et supprimer des machines virtuelles Hyper-V via une interface web moderne.

L'application repose sur :
- **Frontend** : HTML, CSS, JavaScript
- **Backend** : Python (Flask)
- **Automatisation** : PowerShell + Hyper-V

---

## 📁 Architecture du projet

Le projet devra respecter l'arborescence suivante :

```
hyperv-manager/
│
├── backend/
│   ├── app.py                # API Flask
│   ├── requirements.txt       # Dépendances Python
│   └── powershell/
│       ├── create_vm.ps1      # Créer une VM
│       ├── get_vms.ps1        # Lister les VMs
│       ├── start_vm.ps1       # Démarrer une VM
│       ├── stop_vm.ps1        # Arrêter une VM
│       └── remove_vm.ps1      # Supprimer une VM
│
├── frontend/
│   ├── index.html             # Interface utilisateur
│   ├── css/
│   │   └── style.css          # Styles de l'interface
│   └── js/
│       └── main.js            # Logique JavaScript
│
└── README.md                  # Documentation
```

---

## 📦 Partie 1 : Préparation de l'environnement

### 1. Installer Hyper-V

Activez Hyper-V sur Windows :
1. **Panneau de configuration** → **Programmes** → **Activer les fonctionnalités Windows**
2. Cocher **Hyper-V** puis redémarrer.

### 2. Configurer PowerShell

Ouvrir PowerShell en administrateur et exécuter :
```powershell
Set-ExecutionPolicy RemoteSigned
```

### 3. Installer Python et Flask

Dans le dossier `backend/` :
```bash
pip install flask flask-cors
pip freeze > requirements.txt
```

---

## 💻 Partie 2 : Développement des Scripts PowerShell

### 1. Script : create_vm.ps1

**Objectif** : créer une VM (nom, RAM, CPU, disque, switch).

⚠️ **La taille du disque sera créée en dynamique.**

**Travail demandé** :
Écrire un script qui :
- Crée un disque `.vhdx` en mode **dynamique** (`-Dynamic`)
- Crée la VM avec `New-VM`
- Configure CPU + RAM
- Connecte au switch virtuel
- Retourne un message clair en JSON

**Paramètres** :
- `Name` : Nom de la VM
- `MemoryMB` : Mémoire en Mo
- `CPUCount` : Nombre de processeurs
- `DiskGB` : Taille du disque en Go
- `SwitchName` : Nom du switch virtuel

**Exemple de commandes PowerShell** :
```powershell
New-VM -Name $Name -MemoryStartupBytes ($MemoryMB * 1MB) -Generation 2
Set-VMProcessor -VM $vm -Count $CPUCount
New-VHD -Path $vhdPath -SizeBytes ($DiskGB * 1GB) -Dynamic
Add-VMHardDiskDrive -VM $vm -Path $vhdPath
Connect-VMNetworkAdapter -VM $vm -SwitchName $SwitchName
```

---

### 2. Script : get_vms.ps1

**Objectif** : lister toutes les VM Hyper-V.

**Travail demandé** :
- Utiliser `Get-VM`
- Sélectionner : **Name, State, CPUUsage, MemoryAssigned, Uptime**
- Convertir en JSON via `ConvertTo-Json`

**Exemple** :
```powershell
$vms = Get-VM
$vmList = @()
foreach ($vm in $vms) {
    $vmObj = @{
        Name = $vm.Name
        State = $vm.State.ToString()
        CPUUsage = "$($vm.CPUUsage)%"
        MemoryAssigned = [math]::Round($memory.Assigned / 1MB, 0)
        Uptime = "..."
    }
    $vmList += $vmObj
}
$result = @{ success = $true; vms = $vmList }
$result | ConvertTo-Json -Depth 10
```

---

### 3. Scripts : start_vm.ps1, stop_vm.ps1, remove_vm.ps1

**Objectif** : piloter les VM.

**Travail demandé** :
- Démarrer une VM (`Start-VM`)
- Arrêter une VM (`Stop-VM -Force`)
- Supprimer une VM (`Remove-VM -Force`)

Chaque script doit :
- Prendre un paramètre obligatoire : `Name`
- Gérer les erreurs avec `try/catch`
- Retourner un message clair en JSON

**Exemple start_vm.ps1** :
```powershell
param([Parameter(Mandatory=$true)][string]$Name)

try {
    $vm = Get-VM -Name $Name -ErrorAction Stop
    Start-VM -VM $vm -ErrorAction Stop
    @{ success = $true; message = "VM started" } | ConvertTo-Json
}
catch {
    @{ success = $false; error = $_.Exception.Message } | ConvertTo-Json
    exit 1
}
```

---

## 🐍 Partie 3 : Développement du Backend (Flask)

Dans `backend/app.py`, créer une API REST.

### ⚙️ Routes demandées

| Méthode | Route         | Action                    |
|---------|---------------|---------------------------|
| POST    | /create_vm    | Exécute create_vm.ps1     |
| GET     | /vms          | Exécute get_vms.ps1       |
| POST    | /start_vm     | Exécute start_vm.ps1      |
| POST    | /stop_vm      | Exécute stop_vm.ps1       |
| POST    | /remove_vm    | Exécute remove_vm.ps1     |

### Travail demandé

- Utiliser `subprocess.run()` pour exécuter PowerShell
- Retourner des réponses JSON
- Gérer erreurs / codes retour

**Exemple** :
```python
from flask import Flask, request, jsonify
import subprocess
import json

app = Flask(__name__)

def run_powershell_script(script_name, *args):
    cmd = ['powershell.exe', '-ExecutionPolicy', 'Bypass', '-File', script_path] + list(args)
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    
    if result.returncode != 0:
        return {'success': False, 'error': result.stderr}
    
    return {'success': True, 'data': json.loads(result.stdout.strip())}

@app.route('/create_vm', methods=['POST'])
def create_vm():
    data = request.json
    result = run_powershell_script('create_vm.ps1', data['name'], str(data['memoryMB']), ...)
    return jsonify(result)
```

### Test du backend

```bash
python app.py
```

Accéder à : **http://localhost:5000/**

---

## 🌐 Partie 4 : Développement du Frontend

### 1. HTML (index.html)

Créer une interface simple avec :
- **Formulaire de création de VM**
- **Tableau affichant les VM**
- **Boutons Start / Stop / Delete** pour chaque VM

**Contenu attendu** :
- `<form>` avec champs : name, RAM, CPU, disk, switch
- `<table>` pour afficher les VMs
- `<button>` pour rafraîchir la liste

**Exemple** :
```html
<form id="createVmForm">
    <input type="text" id="vmName" name="name" required>
    <input type="number" id="memoryMB" name="memoryMB" min="512">
    <button type="submit">Créer la VM</button>
</form>

<table id="vmTable">
    <thead>
        <tr>
            <th>Nom</th>
            <th>État</th>
            <th>CPU</th>
            <th>Mémoire</th>
            <th>Uptime</th>
            <th>Actions</th>
        </tr>
    </thead>
    <tbody id="vmTableBody"></tbody>
</table>
```

---

### 2. CSS (style.css)

**Objectif** : créer une interface propre et moderne.

- Styles pour tableaux et formulaires
- Mise en page simple, sobre et intuitive
- Badges colorés pour les états (Running = vert, Off = rouge)

**Exemple** :
```css
body {
    font-family: 'Segoe UI', sans-serif;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.state-running {
    background: #d4edda;
    color: #155724;
    padding: 4px 12px;
    border-radius: 12px;
}
```

---

### 3. JavaScript (main.js)

**Objectif** : communiquer avec Flask via `fetch()`.

**Fonctionnalités attendues** :
- `loadVMs()` → `GET /vms` → remplir le tableau
- Envoi du formulaire → `POST /create_vm`
- Gestion des boutons Start / Stop / Delete
- Messages d'erreur / succès

**Exemple** :
```javascript
const API_BASE_URL = 'http://localhost:5000';

async function loadVMs() {
    const response = await fetch(`${API_BASE_URL}/vms`);
    const result = await response.json();
    
    if (result.success && result.data.vms) {
        displayVMs(result.data.vms);
    }
}

async function startVM(vmName) {
    const response = await fetch(`${API_BASE_URL}/start_vm`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name: vmName })
    });
    
    const result = await response.json();
    showMessage(result.data.message, 'success');
    loadVMs();
}
```

---

## ✅ Partie 5 : Tests fonctionnels

### 1. Tester la création d'une VM

1. Remplir le formulaire
2. Vérifier dans Hyper-V que la VM est créée

### 2. Lister les VMs

Le tableau doit s'actualiser correctement

### 3. Démarrer / Arrêter / Supprimer une VM

- Tester chaque action depuis l'interface web
- Vérifier le résultat dans Hyper-V

---

## ❓ Partie 6 : Questions pour validation du TP

### 1. Quelle différence entre Backend, Frontend et Automatisation PowerShell ?

**Réponse attendue** :
- **Frontend** : Interface utilisateur (HTML/CSS/JS) visible par l'utilisateur
- **Backend** : Serveur API (Flask) qui orchestre les demandes
- **PowerShell** : Exécute les commandes Hyper-V réelles au niveau système

---

### 2. Pourquoi utilise-t-on ConvertTo-Json côté PowerShell ?

**Réponse attendue** :
- Standardise la communication entre PowerShell et Flask
- Format JSON facilement parsable en Python
- Structuré, typé et compatible REST API
- Évite les problèmes d'encodage

---

### 3. Pourquoi Flask utilise subprocess.run() ?

**Réponse attendue** :
- Permet d'exécuter des commandes externes (PowerShell) depuis Python
- Capture stdout/stderr pour récupérer les résultats
- Gère les timeout pour éviter blocages
- Sécurisé avec `capture_output=True`

---

### 4. Comment sécuriser l'accès à l'API Hyper-V ?

**Réponse attendue** :
- **Authentification** : JWT, OAuth, ou sessions
- **HTTPS** : Chiffrement TLS/SSL
- **Validation** : Vérifier les entrées utilisateur
- **Rate limiting** : Limiter les requêtes
- **Firewall** : Restreindre l'accès réseau
- **Logs** : Audit des actions
- **Permissions Windows** : RBAC

---

### 5. Comment améliorer l'interface (UX/UI) ?

**Réponse attendue** :
- **Animations** lors des actions (transitions CSS)
- **Graphiques** de consommation ressources (Chart.js)
- **Thème sombre/clair** (switcher)
- **Recherche et filtres** dans le tableau
- **Tri** par colonnes (clic sur header)
- **Pagination** pour nombreuses VMs
- **Icônes** Font Awesome
- **Toast notifications** (non-intrusives)
- **Dashboard** avec stats globales
- **WebSocket** pour updates en temps réel

---

## 🏆 Critères d'évaluation

| Critère                              | Points |
|--------------------------------------|--------|
| Scripts PowerShell fonctionnels      | /4     |
| API Flask complète                   | /4     |
| Interface web fonctionnelle          | /4     |
| Gestion des erreurs                  | /3     |
| Qualité du code                      | /2     |
| Réponses aux questions               | /3     |
| **Total**                            | **/20** |

---

## 📚 Ressources utiles

### PowerShell Hyper-V
- [Get-VM](https://docs.microsoft.com/powershell/module/hyper-v/get-vm)
- [New-VM](https://docs.microsoft.com/powershell/module/hyper-v/new-vm)
- [Start-VM](https://docs.microsoft.com/powershell/module/hyper-v/start-vm)

### Flask
- [Documentation Flask](https://flask.palletsprojects.com/)
- [Flask CORS](https://flask-cors.readthedocs.io/)

### JavaScript Fetch API
- [MDN Fetch](https://developer.mozilla.org/fr/docs/Web/API/Fetch_API)

---

## 🎓 Conclusion

Ce TP vous permet de maîtriser :
- L'orchestration d'une application multi-couches
- L'intégration PowerShell / Python / JavaScript
- Les API REST et la communication asynchrone
- La gestion de machines virtuelles

**Bon courage ! 🚀**
