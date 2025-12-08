# Hyper-V Manager - Application Web de Gestion de VMs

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

Projet académique - TP Hyper-V Manager
