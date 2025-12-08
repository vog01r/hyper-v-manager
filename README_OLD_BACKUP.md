# HyperV Manager

Une interface web complète pour gérer vos machines virtuelles Hyper-V via PowerShell et Flask.

## 📋 Prérequis

- Windows 10/11 ou Windows Server avec Hyper-V activé
- Python 3.8 ou supérieur
- PowerShell 5.1 ou supérieur
- Accès administrateur pour exécuter les scripts PowerShell

## 🚀 Installation

### 1. Installer les dépendances Python

Ouvrez PowerShell ou CMD dans le dossier `backend` et exécutez:

```powershell
cd backend
pip install -r requirements.txt
```

### 2. Configurer la politique d'exécution PowerShell

Pour permettre l'exécution des scripts PowerShell, vous devez configurer la politique d'exécution. Ouvrez PowerShell **en tant qu'administrateur** et exécutez:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

Ou pour une configuration plus restrictive (recommandé):

```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
```

**Note:** La configuration `Bypass` dans le scope `Process` s'applique uniquement à la session PowerShell actuelle et est plus sécurisée.

### 3. Vérifier les switches virtuels Hyper-V

Avant de créer une VM, assurez-vous qu'un switch virtuel existe. Pour lister les switches disponibles:

```powershell
Get-VMSwitch
```

Notez le nom du switch que vous souhaitez utiliser (par exemple: "Default Switch" ou "External Switch").

## 🏃 Exécution

### Démarrer le serveur Flask

Dans le dossier `backend`, exécutez:

```powershell
python app.py
```

Le serveur Flask démarrera sur `http://localhost:5000`.

### Accéder à l'interface web

1. Ouvrez votre navigateur web
2. Naviguez vers `http://localhost:5000` (si vous avez configuré un serveur web pour servir les fichiers frontend)
   
   **OU**
   
   Ouvrez directement le fichier `frontend/index.html` dans votre navigateur.

**Note:** Si vous ouvrez directement `index.html`, assurez-vous que le serveur Flask est bien démarré car le JavaScript fait des appels API vers `http://localhost:5000`.

### Alternative: Servir le frontend avec Flask

Pour une meilleure expérience, vous pouvez modifier `app.py` pour servir également les fichiers statiques du frontend. Ajoutez cette route:

```python
@app.route('/')
def index():
    return send_from_directory('../frontend', 'index.html')

@app.route('/<path:path>')
def serve_static(path):
    return send_from_directory('../frontend', path)
```

Puis accédez à `http://localhost:5000` directement.

## 📖 Utilisation

### Créer une VM

1. Remplissez le formulaire avec:
   - **Nom de la VM**: Un nom unique pour votre machine virtuelle
   - **Mémoire (MB)**: Minimum 512 MB
   - **Nombre de CPU**: Minimum 1
   - **Taille du disque (GB)**: Minimum 1 GB
   - **Nom du switch virtuel**: Le nom exact d'un switch Hyper-V existant

2. Cliquez sur "Créer la VM"

### Gérer les VMs

- **Actualiser**: Cliquez sur le bouton "Actualiser" pour mettre à jour la liste des VMs
- **Démarrer**: Cliquez sur "Démarrer" pour démarrer une VM arrêtée
- **Arrêter**: Cliquez sur "Arrêter" pour arrêter une VM en cours d'exécution
- **Supprimer**: Cliquez sur "Supprimer" pour supprimer définitivement une VM (avec confirmation)

## 🏗️ Architecture

```
hyperv-manager/
│
├── backend/
│   ├── app.py                 # Serveur Flask avec routes API
│   ├── requirements.txt       # Dépendances Python
│   └── powershell/
│       ├── create_vm.ps1      # Script de création de VM
│       ├── get_vms.ps1        # Script de récupération des VMs
│       ├── start_vm.ps1       # Script de démarrage de VM
│       ├── stop_vm.ps1        # Script d'arrêt de VM
│       └── remove_vm.ps1      # Script de suppression de VM
│
├── frontend/
│   ├── index.html            # Interface utilisateur principale
│   ├── css/
│   │   └── style.css         # Styles CSS modernes
│   └── js/
│       └── main.js           # Logique JavaScript et appels API
│
└── # Hyper-V Manager - Application Web de Gestion de VMs

Application complète permettant de créer, lister, démarrer, arrêter et supprimer des machines virtuelles Hyper-V via une interface web moderne.

## 📋 Architecture du projet

```
hyperv-manager/
│
├── backend/
│   ├── app.py                # API Flask
│   ├── requirements.txt       # Dépendances Python
│   └── powershell/
│       ├── create_vm.ps1      # Créer une VM (disque dynamique)
│       ├── get_vms.ps1        # Lister les VMs (Name, State, CPU, RAM, Uptime)
│       ├── start_vm.ps1       # Démarrer une VM
│       ├── stop_vm.ps1        # Arrêter une VM
│       └── remove_vm.ps1      # Supprimer une VM
│
├── frontend/
│   ├── index.html             # Interface utilisateur
│   ├── css/
│   │   └── style.css          # Styles modernes et responsifs
│   └── js/
│       └── main.js            # Logique JavaScript (fetch API)
│
└── README.md                  # Documentation
```

## 🚀 Installation et Configuration

### 1. Prérequis

- **Windows 10/11 Pro** ou **Windows Server**
- **Hyper-V** activé
- **Python 3.8+**
- **PowerShell 5.1+** (exécution en administrateur)

### 2. Activer Hyper-V

```powershell
# Via Panneau de configuration
Panneau de configuration → Programmes → Activer les fonctionnalités Windows
# Cocher "Hyper-V" puis redémarrer

# Ou via PowerShell (admin)
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
```

### 3. Configurer PowerShell

```powershell
# Exécuter en tant qu'administrateur
Set-ExecutionPolicy RemoteSigned
```

### 4. Installer les dépendances Python

```bash
cd backend
pip install -r requirements.txt
```

## 🏃 Démarrage de l'application

### Méthode 1 : Utiliser le script de démarrage (Recommandé)

```powershell
.\start.ps1
```

### Méthode 2 : Démarrage manuel

```bash
cd backend
python app.py
```

L'application sera accessible sur : **http://localhost:5000**

## 🎯 Fonctionnalités

### Backend (Flask - API REST)

| Méthode | Route         | Action                    | Paramètres                                          |
|---------|---------------|---------------------------|-----------------------------------------------------|
| POST    | /create_vm    | Créer une VM              | name, memoryMB, cpuCount, diskGB, switchName        |
| GET     | /vms          | Lister toutes les VMs     | -                                                   |
| POST    | /start_vm     | Démarrer une VM           | name                                                |
| POST    | /stop_vm      | Arrêter une VM            | name                                                |
| POST    | /remove_vm    | Supprimer une VM          | name                                                |

### Frontend (HTML/CSS/JavaScript)

- **Formulaire de création de VM** avec validation
- **Tableau dynamique** affichant :
  - Nom de la VM
  - État (Running, Off, etc.)
  - Utilisation CPU
  - Mémoire assignée (MB)
  - Uptime
- **Boutons d'action** : Start, Stop, Delete
- **Messages de notification** (succès, erreur, info)
- **Interface moderne et responsive**

### Scripts PowerShell

#### create_vm.ps1
- Crée un disque virtuel **.vhdx en mode dynamique** (⚠️ taille dynamique)
- Configure la VM avec les paramètres spécifiés (CPU, RAM)
- Connecte la VM au switch virtuel
- Retourne un message JSON

#### get_vms.ps1
- Liste toutes les VMs avec `Get-VM`
- Sélectionne : **Name, State, CPUUsage, MemoryAssigned, Uptime**
- Convertit le résultat en JSON (`ConvertTo-Json`)

#### start_vm.ps1, stop_vm.ps1, remove_vm.ps1
- Gèrent le cycle de vie des VMs
- Validation de l'existence de la VM
- Gestion des erreurs avec messages clairs
- Retour JSON structuré

## 🧪 Tests fonctionnels

### 1. Tester la création d'une VM

1. Remplir le formulaire avec :
   - Nom : `TestVM`
   - RAM : `2048` MB
   - CPU : `2`
   - Disque : `40` GB
   - Switch : `Default Switch` (ou le nom de votre switch)

2. Cliquer sur **Créer la VM**

3. Vérifier dans **Gestionnaire Hyper-V** que la VM est créée

### 2. Lister les VMs

- Le tableau se met à jour automatiquement
- Cliquer sur **Actualiser** pour forcer le rafraîchissement

### 3. Démarrer / Arrêter / Supprimer une VM

- Utiliser les boutons correspondants dans le tableau
- Une confirmation est demandée pour les actions critiques
- Le statut se met à jour après chaque action

## 📚 Questions de validation du TP

### 1. Quelle différence entre Backend, Frontend et Automatisation PowerShell ?

- **Frontend** : Interface utilisateur (HTML/CSS/JS) - Ce que l'utilisateur voit et manipule
- **Backend** : Serveur API (Flask/Python) - Logique métier et orchestration
- **Automatisation PowerShell** : Scripts exécutant les commandes Hyper-V réelles

### 2. Pourquoi utilise-t-on ConvertTo-Json côté PowerShell ?

Pour standardiser la communication entre PowerShell et Flask. Le JSON est :
- Facile à parser en Python
- Structuré et typé
- Compatible avec l'API REST

### 3. Pourquoi Flask utilise subprocess.run() ?

`subprocess.run()` permet d'exécuter des commandes externes (PowerShell) depuis Python :
- Capture stdout/stderr
- Gère les timeout
- Retourne le code de sortie
- Sécurisé avec `capture_output=True`

### 4. Comment sécuriser l'accès à l'API Hyper-V ?

- Authentification JWT/OAuth
- HTTPS (TLS/SSL)
- Validation des entrées utilisateur
- Rate limiting
- Restriction d'accès réseau (firewall)
- Logs d'audit
- Permissions utilisateur Windows

### 5. Comment améliorer l'interface (UX/UI) ?

- **Animations** lors des actions
- **Graphiques** de consommation ressources
- **Thème sombre/clair**
- **Recherche et filtres** dans le tableau
- **Tri** par colonnes
- **Pagination** pour nombreuses VMs
- **Icônes** pour les actions
- **Toast notifications** au lieu de messages fixes
- **Dashboard** avec statistiques globales

## 🔧 Technologies utilisées

- **Backend** : Python 3, Flask, Flask-CORS
- **Frontend** : HTML5, CSS3, JavaScript (ES6+)
- **Automatisation** : PowerShell 5.1+, Hyper-V
- **API** : REST (JSON)

## 📝 Notes importantes

- ⚠️ **Exécuter en tant qu'administrateur** pour gérer Hyper-V
- ⚠️ Le disque virtuel est créé en **mode dynamique**
- ⚠️ Vérifier que le switch virtuel existe avant de créer une VM
- 💡 Les VMs sont créées dans le dossier par défaut d'Hyper-V

## 🐛 Dépannage

### Erreur : "Hyper-V not found"
- Vérifier que Hyper-V est activé
- Redémarrer après activation

### Erreur : "Execution Policy"
```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Erreur : "Virtual switch not found"
- Créer un switch virtuel dans Gestionnaire Hyper-V
- Utiliser le nom exact du switch

## 📄 Licence

Projet académique - TP Hyper-V Manager                 # Ce fichier
```

## 🔌 API Endpoints

- `POST /create_vm` - Créer une nouvelle VM
- `GET /vms` - Récupérer la liste de toutes les VMs
- `POST /start_vm` - Démarrer une VM
- `POST /stop_vm` - Arrêter une VM
- `POST /remove_vm` - Supprimer une VM
- `GET /health` - Vérifier l'état du serveur

## ⚠️ Notes importantes

1. **Permissions**: Vous devez exécuter PowerShell et Flask avec des privilèges administrateur pour gérer Hyper-V.

2. **Sécurité**: Ce projet est conçu pour un usage local. Ne l'exposez pas sur Internet sans sécurisation appropriée.

3. **Validation**: Les scripts PowerShell valident les entrées et retournent des messages d'erreur clairs en cas de problème.

4. **Suppression de VM**: La suppression d'une VM est irréversible. Les disques virtuels associés peuvent être supprimés selon la configuration Hyper-V.

## 🐛 Dépannage

### Erreur: "Execution Policy"
Si vous obtenez une erreur de politique d'exécution, exécutez PowerShell en tant qu'administrateur et configurez la politique comme indiqué dans la section Installation.

### Erreur: "VM not found"
Vérifiez que le nom de la VM est correct et qu'elle existe dans Hyper-V.

### Erreur: "Switch not found"
Vérifiez que le nom du switch virtuel est correct en utilisant `Get-VMSwitch` dans PowerShell.

### Le serveur Flask ne démarre pas
Vérifiez que le port 5000 n'est pas déjà utilisé par une autre application.

## 📝 Licence

Ce projet est fourni tel quel, sans garantie.

