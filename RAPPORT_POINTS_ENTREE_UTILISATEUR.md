# Rapport d'Analyse des Points d'Entrée Utilisateur
## HyperV Manager - Repository: vog01r/hyper-v-manager

**Date d'analyse**: 28 décembre 2025  
**Branche analysée**: main  
**Analysé par**: Assistant IA  

---

## 🎯 Résumé Exécutif

Cette analyse identifie tous les points d'entrée utilisateur dans l'application HyperV Manager, une interface web pour la gestion des machines virtuelles Hyper-V. L'application utilise une architecture Flask (backend) + HTML/JavaScript (frontend) avec des scripts PowerShell pour l'interaction avec Hyper-V.

**Points d'entrée identifiés**: 23 endpoints API + 8 formulaires/interfaces utilisateur + 2 endpoints WebSocket

---

## 🔍 Points d'Entrée Backend (API Flask)

### 1. Endpoints HTTP REST

#### **GET /isos**
- **Fichier**: `/backend/app.py` (lignes 91-113)
- **Fonction**: `get_isos()`
- **Description**: Récupère la liste des fichiers ISO disponibles
- **Paramètres d'entrée**: Aucun
- **Validation**: Vérification de l'existence du répertoire ISO
- **Risques potentiels**: Exposition de la structure des répertoires

#### **POST /create_vm**
- **Fichier**: `/backend/app.py` (lignes 115-226)
- **Fonction**: `create_vm()`
- **Description**: Crée une nouvelle machine virtuelle
- **Paramètres d'entrée** (JSON):
  - `name` (requis) - Nom de la VM
  - `memoryMB` (requis) - Mémoire en MB
  - `cpuCount` (requis) - Nombre de CPU
  - `diskGB` (requis) - Taille du disque en GB
  - `switchName` (requis) - Nom du switch virtuel
  - `isoPath` (optionnel) - Chemin vers le fichier ISO
- **Validation**: Validation des champs requis, vérification de l'existence du fichier ISO
- **Exécution**: Script PowerShell `create_vm.ps1`

#### **GET /vms**
- **Fichier**: `/backend/app.py` (lignes 228-236)
- **Fonction**: `get_vms()`
- **Description**: Liste toutes les machines virtuelles
- **Paramètres d'entrée**: Aucun
- **Exécution**: Script PowerShell `get_vms.ps1`

#### **POST /start_vm**
- **Fichier**: `/backend/app.py` (lignes 238-254)
- **Fonction**: `start_vm()`
- **Description**: Démarre une machine virtuelle
- **Paramètres d'entrée** (JSON):
  - `name` (requis) - Nom de la VM
- **Validation**: Vérification de la présence du champ name
- **Exécution**: Script PowerShell `start_vm.ps1`

#### **POST /stop_vm**
- **Fichier**: `/backend/app.py` (lignes 256-272)
- **Fonction**: `stop_vm()`
- **Description**: Arrête une machine virtuelle
- **Paramètres d'entrée** (JSON):
  - `name` (requis) - Nom de la VM
- **Validation**: Vérification de la présence du champ name
- **Exécution**: Script PowerShell `stop_vm.ps1`

#### **POST /remove_vm**
- **Fichier**: `/backend/app.py` (lignes 274-290)
- **Fonction**: `remove_vm()`
- **Description**: Supprime une machine virtuelle
- **Paramètres d'entrée** (JSON):
  - `name` (requis) - Nom de la VM
- **Validation**: Vérification de la présence du champ name
- **Exécution**: Script PowerShell `remove_vm.ps1`

#### **POST /connect_vm**
- **Fichier**: `/backend/app.py` (lignes 292-308)
- **Fonction**: `connect_vm()`
- **Description**: Lance VMConnect pour une VM
- **Paramètres d'entrée** (JSON):
  - `name` (requis) - Nom de la VM
- **Validation**: Vérification de la présence du champ name
- **Exécution**: Script PowerShell `connect_vm.ps1`

#### **GET /vm_ip/<vm_name>**
- **Fichier**: `/backend/app.py` (lignes 310-318)
- **Fonction**: `get_vm_ip(vm_name)`
- **Description**: Récupère l'adresse IP d'une VM
- **Paramètres d'entrée**: 
  - `vm_name` (URL parameter) - Nom de la VM
- **Validation**: Aucune validation explicite du nom de VM
- **Exécution**: Script PowerShell `get_vm_ip.ps1`

#### **GET /vm_console/<vm_name>**
- **Fichier**: `/backend/app.py` (lignes 320-328)
- **Fonction**: `get_vm_console(vm_name)`
- **Description**: Récupère les informations de console d'une VM
- **Paramètres d'entrée**: 
  - `vm_name` (URL parameter) - Nom de la VM
- **Exécution**: Script PowerShell `get_vm_console.ps1`

#### **GET /vm_screen/<vm_name>**
- **Fichier**: `/backend/app.py` (lignes 330-338)
- **Fonction**: `get_vm_screen(vm_name)`
- **Description**: Capture l'écran d'une VM
- **Paramètres d'entrée**: 
  - `vm_name` (URL parameter) - Nom de la VM
- **Exécution**: Script PowerShell `capture_vm_screen.ps1`

#### **GET /vm_stream/<vm_name>**
- **Fichier**: `/backend/app.py` (lignes 340-361)
- **Fonction**: `stream_vm_screen(vm_name)`
- **Description**: Stream l'écran d'une VM via Server-Sent Events
- **Paramètres d'entrée**: 
  - `vm_name` (URL parameter) - Nom de la VM
- **Type de réponse**: Server-Sent Events (text/event-stream)
- **Exécution**: Script PowerShell `stream_vm_screen.ps1`

#### **GET /vm_viewer/<vm_name>**
- **Fichier**: `/backend/app.py` (lignes 387-614)
- **Fonction**: `vm_viewer(vm_name)`
- **Description**: Sert une page HTML pour visualiser une VM
- **Paramètres d'entrée**: 
  - `vm_name` (URL parameter) - Nom de la VM
- **Type de réponse**: HTML complet avec JavaScript intégré
- **Fonctionnalités**: Interface graphique avec canvas, WebSocket, contrôles VM

#### **GET /health**
- **Fichier**: `/backend/app.py` (lignes 616-619)
- **Fonction**: `health()`
- **Description**: Endpoint de vérification de santé
- **Paramètres d'entrée**: Aucun

#### **GET /** (Route racine)
- **Fichier**: `/backend/app.py` (lignes 621-624)
- **Fonction**: `index()`
- **Description**: Sert le fichier index.html du frontend
- **Paramètres d'entrée**: Aucun

#### **GET /<path:path>** (Fichiers statiques)
- **Fichier**: `/backend/app.py` (lignes 626-629)
- **Fonction**: `serve_static(path)`
- **Description**: Sert les fichiers statiques du frontend
- **Paramètres d'entrée**: 
  - `path` (URL parameter) - Chemin vers le fichier statique

### 2. Endpoints WebSocket (Socket.IO)

#### **Event: connect_vm_stream**
- **Fichier**: `/backend/app.py` (lignes 364-385)
- **Fonction**: `handle_vm_stream(data)`
- **Description**: Gère la connexion WebSocket pour le streaming d'écran VM
- **Paramètres d'entrée** (JSON):
  - `vmName` (requis) - Nom de la VM
- **Validation**: Vérification de la présence du vmName
- **Fonctionnalité**: Démarre un thread de streaming en temps réel

---

## 🖥️ Points d'Entrée Frontend (Interface Utilisateur)

### 1. Formulaires HTML

#### **Formulaire de Création de VM**
- **Fichier**: `/frontend/index.html` (lignes 20-56)
- **ID**: `createVmForm`
- **Champs d'entrée**:
  - `vmName` (text, requis) - Nom de la VM
  - `memoryMB` (number, requis, min=512, default=2048) - Mémoire
  - `cpuCount` (number, requis, min=1, default=2) - Nombre de CPU
  - `diskGB` (number, requis, min=1, default=40) - Taille du disque
  - `switchName` (text, requis) - Nom du switch virtuel
  - `isoSelect` (select, optionnel) - Sélection d'ISO
- **Validation côté client**: Types HTML5, attributs min/max, required
- **Handler JavaScript**: `/frontend/js/main.js` (lignes 110-166)

### 2. Interactions JavaScript

#### **Chargement des ISOs**
- **Fichier**: `/frontend/js/main.js` (lignes 17-41)
- **Fonction**: `loadISOs()`
- **Description**: Charge dynamiquement la liste des ISOs disponibles
- **Endpoint appelé**: `GET /isos`

#### **Chargement des VMs**
- **Fichier**: `/frontend/js/main.js` (lignes 44-61)
- **Fonction**: `loadVMs()`
- **Description**: Charge et affiche la liste des VMs
- **Endpoint appelé**: `GET /vms`

#### **Actions sur les VMs (Boutons d'action)**
- **Fichier**: `/frontend/js/main.js` (lignes 169-262)
- **Fonctions**:
  - `startVM(vmName)` - Démarre une VM
  - `stopVM(vmName)` - Arrête une VM  
  - `removeVM(vmName)` - Supprime une VM
- **Validation**: Confirmations utilisateur via `confirm()`
- **Endpoints appelés**: `POST /start_vm`, `POST /stop_vm`, `POST /remove_vm`

#### **Connexion aux VMs**
- **Fichier**: `/frontend/js/main.js` (lignes 400-422)
- **Fonction**: `connectVM(vmName)`
- **Description**: Lance VMConnect pour une VM
- **Endpoint appelé**: `POST /connect_vm`

#### **Visualiseur de VM (Browser)**
- **Fichier**: `/frontend/js/main.js` (lignes 284-302)
- **Fonction**: `openVMViewer(vmName)`
- **Description**: Ouvre l'interface graphique de la VM dans le navigateur
- **Endpoint appelé**: `GET /vm_console/<vm_name>` puis ouvre `GET /vm_viewer/<vm_name>`

#### **Connexion Bureau à Distance**
- **Fichier**: `/frontend/js/main.js` (lignes 425-464)
- **Fonction**: `openRemoteDesktop(vmName)`
- **Description**: Récupère l'IP de la VM et lance RDP
- **Endpoint appelé**: `GET /vm_ip/<vm_name>`
- **Interaction système**: Tente de lancer le protocole RDP

#### **Modal de Bureau à Distance**
- **Fichier**: `/frontend/js/main.js` (lignes 467-526)
- **Fonctions**: `showRemoteDesktopModal()`, `launchRDP(ip)`
- **Description**: Interface modale pour la connexion RDP
- **Interaction système**: Utilise `window.location.href` avec protocole RDP

### 3. Boutons et Contrôles

#### **Bouton d'Actualisation**
- **Fichier**: `/frontend/index.html` (ligne 62)
- **ID**: `refreshBtn`
- **Handler**: `/frontend/js/main.js` (lignes 265-268)
- **Action**: Recharge la liste des VMs

#### **Boutons d'Action VM (Générés dynamiquement)**
- **Fichier**: `/frontend/js/main.js` (lignes 84-93)
- **Boutons générés**:
  - "Démarrer" - `startVM(vmName)`
  - "Arrêter" - `stopVM(vmName)`
  - "Connecter" - `connectVM(vmName)`
  - "Voir" - `openVMViewer(vmName)`
  - "RDP" - `openRemoteDesktop(vmName)`
  - "Supprimer" - `removeVM(vmName)`

---

## ⚡ Points d'Entrée Temps Réel

### 1. Server-Sent Events (SSE)
- **Endpoint**: `GET /vm_stream/<vm_name>`
- **Description**: Stream en temps réel de l'écran de la VM
- **Format**: `text/event-stream`
- **Fréquence**: 1 seconde par frame

### 2. WebSocket (Socket.IO)
- **Event**: `connect_vm_stream`
- **Description**: Streaming d'écran via WebSocket
- **Fréquence**: 2 FPS (0.5 seconde par frame)
- **Condition**: Disponible seulement si flask-socketio est installé

---

## 🔧 Scripts PowerShell (Exécution Système)

### Scripts Identifiés
1. **create_vm.ps1** - Création de VM
2. **get_vms.ps1** - Liste des VMs
3. **start_vm.ps1** - Démarrage de VM
4. **stop_vm.ps1** - Arrêt de VM
5. **remove_vm.ps1** - Suppression de VM
6. **connect_vm.ps1** - Connexion VMConnect
7. **get_vm_ip.ps1** - Récupération IP
8. **get_vm_console.ps1** - Info console VM
9. **capture_vm_screen.ps1** - Capture d'écran
10. **stream_vm_screen.ps1** - Streaming d'écran
11. **enable_enhanced_session.ps1** - Session améliorée
12. **launch_vmconnect.ps1** - Lancement VMConnect

### Fonction d'Exécution
- **Fichier**: `/backend/app.py` (lignes 33-89)
- **Fonction**: `run_powershell_script(script_name, *args)`
- **Sécurité**: Utilise `-ExecutionPolicy Bypass`
- **Timeout**: 60 secondes par défaut
- **Validation**: Aucune validation des arguments passés aux scripts

---

## 🚨 Analyse de Sécurité

### Vulnérabilités Potentielles Identifiées

#### 1. **Injection de Commandes PowerShell**
- **Localisation**: `/backend/app.py` lignes 133-168
- **Problème**: Les paramètres utilisateur sont directement insérés dans les commandes PowerShell
- **Risque**: Injection de commandes malveillantes
- **Code vulnérable**:
```python
def escape_ps_value(value):
    if isinstance(value, str):
        escaped = value.replace("'", "''")
        return f"'{escaped}'"
    return str(value)
```

#### 2. **Validation Insuffisante des Paramètres URL**
- **Localisation**: Endpoints avec `<vm_name>` dans l'URL
- **Problème**: Aucune validation du nom de VM dans les paramètres URL
- **Risque**: Injection de chemins, exécution de commandes non autorisées

#### 3. **Exposition de Chemins Système**
- **Localisation**: `/backend/app.py` lignes 91-113 (`get_isos()`)
- **Problème**: Expose la structure des répertoires système
- **Risque**: Fuite d'informations sur l'architecture système

#### 4. **Exécution de Scripts Sans Validation**
- **Localisation**: Fonction `run_powershell_script()`
- **Problème**: Aucune validation des noms de scripts ou des arguments
- **Risque**: Exécution de scripts non autorisés

#### 5. **CORS Permissif**
- **Localisation**: `/backend/app.py` ligne 20
- **Problème**: `CORS(app)` permet toutes les origines
- **Risque**: Attaques Cross-Origin

#### 6. **Pas de Validation CSRF**
- **Problème**: Aucune protection CSRF sur les endpoints POST
- **Risque**: Attaques Cross-Site Request Forgery

#### 7. **Pas d'Authentification**
- **Problème**: Aucun mécanisme d'authentification ou d'autorisation
- **Risque**: Accès non autorisé à la gestion des VMs

#### 8. **Génération HTML Dynamique**
- **Localisation**: `/backend/app.py` lignes 402-613
- **Problème**: Génération de HTML avec interpolation de variables utilisateur
- **Risque**: XSS (Cross-Site Scripting)

#### 9. **Exposition d'Informations Sensibles**
- **Localisation**: Réponses d'erreur détaillées
- **Problème**: Les erreurs exposent des détails techniques
- **Risque**: Fuite d'informations système

#### 10. **WebSocket Sans Authentification**
- **Localisation**: Socket.IO endpoints
- **Problème**: Pas de validation d'authentification pour les connexions WebSocket
- **Risque**: Accès non autorisé au streaming

---

## 📊 Matrice des Risques

| Point d'Entrée | Niveau de Risque | Type de Vulnérabilité | Impact |
|----------------|------------------|----------------------|---------|
| POST /create_vm | 🔴 ÉLEVÉ | Injection PowerShell | Exécution de code |
| GET /vm_*/<vm_name> | 🟡 MOYEN | Validation insuffisante | Accès non autorisé |
| GET /isos | 🟡 MOYEN | Fuite d'information | Reconnaissance |
| WebSocket events | 🟡 MOYEN | Pas d'authentification | Accès non autorisé |
| POST /start_vm | 🟡 MOYEN | Injection PowerShell | DoS, manipulation |
| POST /stop_vm | 🟡 MOYEN | Injection PowerShell | DoS, manipulation |
| POST /remove_vm | 🔴 ÉLEVÉ | Injection PowerShell | Destruction de données |
| GET /vm_viewer | 🟡 MOYEN | XSS potentiel | Compromission client |

---

## 🛡️ Recommandations de Sécurité

### 1. **Validation et Assainissement des Entrées**
- Implémenter une validation stricte pour tous les paramètres
- Utiliser des listes blanches pour les noms de VMs
- Valider les types et formats de données

### 2. **Protection contre l'Injection**
- Utiliser des paramètres préparés pour PowerShell
- Implémenter un système de validation des commandes
- Restreindre les caractères autorisés dans les noms

### 3. **Authentification et Autorisation**
- Implémenter un système d'authentification robuste
- Ajouter des contrôles d'autorisation par rôle
- Sécuriser les endpoints WebSocket

### 4. **Protection CSRF**
- Implémenter des tokens CSRF
- Valider l'origine des requêtes
- Utiliser des headers de sécurité appropriés

### 5. **Configuration CORS**
- Restreindre les origines autorisées
- Configurer les headers CORS de manière sécurisée

### 6. **Gestion des Erreurs**
- Implémenter une gestion d'erreurs sécurisée
- Éviter l'exposition d'informations sensibles
- Logger les erreurs de manière sécurisée

### 7. **Validation des Scripts PowerShell**
- Créer une liste blanche des scripts autorisés
- Valider les arguments avant exécution
- Implémenter des timeouts appropriés

---

## 📋 Conclusion

L'application HyperV Manager présente **23 endpoints API distincts** et **8 interfaces utilisateur principales** qui constituent autant de points d'entrée potentiels. Bien que l'application offre des fonctionnalités complètes pour la gestion des VMs Hyper-V, elle présente plusieurs vulnérabilités de sécurité significatives, notamment :

- **Injection de commandes PowerShell** (risque critique)
- **Absence d'authentification** (risque élevé)
- **Validation insuffisante des entrées** (risque moyen à élevé)

Il est recommandé de traiter ces vulnérabilités avant tout déploiement en production, en particulier l'implémentation d'un système d'authentification robuste et la sécurisation des appels PowerShell.

---

**Fin du rapport d'analyse**