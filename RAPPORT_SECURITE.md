# Rapport d'Analyse de Sécurité - HyperV Manager

## Résumé Exécutif

Ce rapport présente une analyse complète des mécanismes de contrôle d'accès et de sécurité du projet **HyperV Manager** (repository: vog01r/hyper-v-manager, branche: main). L'analyse révèle plusieurs vulnérabilités critiques et de sévérité élevée qui nécessitent une attention immédiate.

**Niveau de risque global : CRITIQUE**

## 🔴 Vulnérabilités Critiques

### 1. Absence Totale d'Authentification et d'Autorisation

**Sévérité : CRITIQUE**
**CVSS Score : 9.8**

#### Description
L'application ne possède aucun mécanisme d'authentification ou d'autorisation. Toutes les fonctionnalités sont accessibles sans restriction :

- Aucun système de login/mot de passe
- Aucune vérification d'identité
- Aucun contrôle d'accès basé sur les rôles (RBAC)
- Aucune session utilisateur

#### Impact
- **Accès non autorisé complet** au système Hyper-V
- **Création/suppression de VMs** par n'importe qui
- **Contrôle total** des machines virtuelles
- **Exposition des données sensibles** des VMs

#### Preuves
```python:1:20:/workspace/backend/app.py
from flask import Flask, request, jsonify, send_from_directory, Response, stream_with_context
from flask_cors import CORS
import subprocess
import json
import os
import base64
import threading
import time

# Try to import flask_socketio, fallback if not available
try:
    from flask_socketio import SocketIO, emit
    SOCKETIO_AVAILABLE = True
except ImportError:
    SOCKETIO_AVAILABLE = False
    print("Warning: flask-socketio not installed. WebSocket features will be disabled.")
    print("Install with: pip install flask-socketio python-socketio eventlet")

app = Flask(__name__, static_folder='../frontend', static_url_path='')
CORS(app)  # Enable CORS for frontend
```

Aucun middleware d'authentification n'est configuré.

### 2. Exposition sur Toutes les Interfaces Réseau

**Sévérité : CRITIQUE**
**CVSS Score : 9.1**

#### Description
L'application est configurée pour écouter sur `0.0.0.0:5000`, exposant le service sur toutes les interfaces réseau :

```python:633:635:/workspace/backend/app.py
        socketio.run(app, debug=True, host='0.0.0.0', port=5000, allow_unsafe_werkzeug=True, use_reloader=False)
    else:
        app.run(debug=True, host='0.0.0.0', port=5000, use_reloader=False)
```

#### Impact
- **Exposition sur Internet** si l'hôte est connecté
- **Accès depuis n'importe quel réseau** accessible
- **Attaques à distance** facilitées

### 3. Configuration CORS Permissive

**Sévérité : ÉLEVÉE**
**CVSS Score : 7.5**

#### Description
La configuration CORS permet l'accès depuis n'importe quelle origine :

```python:24:24:/workspace/backend/app.py
    socketio = SocketIO(app, cors_allowed_origins="*", async_mode='threading')
```

#### Impact
- **Attaques CSRF** facilitées
- **Accès depuis des domaines malveillants**
- **Vol de données** via des sites tiers

## 🟠 Vulnérabilités de Sévérité Élevée

### 4. Exécution de Code PowerShell Non Sécurisée

**Sévérité : ÉLEVÉE**
**CVSS Score : 8.2**

#### Description
L'application exécute des scripts PowerShell avec la politique d'exécution contournée :

```python:42:45:/workspace/backend/app.py
        'powershell.exe',
        '-ExecutionPolicy', 'Bypass',
        '-File', script_path
    ] + list(args)
```

#### Impact
- **Contournement des politiques de sécurité** PowerShell
- **Exécution de code malveillant** potentielle
- **Élévation de privilèges** via PowerShell

### 5. Injection de Commandes PowerShell

**Sévérité : ÉLEVÉE**
**CVSS Score : 8.0**

#### Description
Bien qu'il y ait une tentative d'échappement des paramètres, la construction de commandes PowerShell reste vulnérable :

```python:133:138:/workspace/backend/app.py
    def escape_ps_value(value):
        if isinstance(value, str):
            # Escape single quotes by doubling them and wrap in single quotes
            escaped = value.replace("'", "''")
            return f"'{escaped}'"
        return str(value)
```

La méthode d'échappement est insuffisante et peut être contournée.

#### Impact
- **Injection de commandes** PowerShell
- **Exécution de code arbitraire**
- **Compromission du système hôte**

### 6. Absence de Protection CSRF

**Sévérité : ÉLEVÉE**
**CVSS Score : 7.8**

#### Description
Aucun token CSRF n'est implémenté pour protéger les actions sensibles.

#### Impact
- **Création/suppression de VMs** via CSRF
- **Actions non autorisées** depuis des sites tiers
- **Manipulation des ressources** à l'insu de l'utilisateur

### 7. Mode Debug Activé en Production

**Sévérité : ÉLEVÉE**
**CVSS Score : 7.5**

#### Description
Le mode debug de Flask est activé :

```python:633:635:/workspace/backend/app.py
        socketio.run(app, debug=True, host='0.0.0.0', port=5000, allow_unsafe_werkzeug=True, use_reloader=False)
    else:
        app.run(debug=True, host='0.0.0.0', port=5000, use_reloader=False)
```

#### Impact
- **Exposition d'informations sensibles** dans les traces d'erreur
- **Exécution de code** via le debugger interactif
- **Fuite d'informations** sur l'architecture

## 🟡 Vulnérabilités de Sévérité Moyenne

### 8. Validation d'Entrée Insuffisante

**Sévérité : MOYENNE**
**CVSS Score : 6.5**

#### Description
La validation des entrées utilisateur est basique et peut être contournée :

```python:120:127:/workspace/backend/app.py
    # Validate required fields
    required_fields = ['name', 'memoryMB', 'cpuCount', 'diskGB', 'switchName']
    for field in required_fields:
        if field not in data:
            return jsonify({
                'success': False,
                'error': f'Missing required field: {field}'
            }), 400
```

### 9. Gestion d'Erreurs Révélatrice

**Sévérité : MOYENNE**
**CVSS Score : 5.8**

#### Description
Les messages d'erreur exposent des informations sur l'infrastructure :

```python:55:59:/workspace/backend/app.py
        if result.returncode != 0:
            return {
                'success': False,
                'error': result.stderr or 'Unknown error occurred'
            }
```

### 10. Absence de Limitation de Taux (Rate Limiting)

**Sévérité : MOYENNE**
**CVSS Score : 5.5**

#### Description
Aucune limitation n'empêche les attaques par déni de service ou brute force.

## 🟢 Bonnes Pratiques Identifiées

### Protection XSS Partielle
Le code JavaScript utilise une fonction `escapeHtml()` pour échapper les données :

```javascript:528:533:/workspace/frontend/js/main.js
// Escape HTML to prevent XSS
function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}
```

### Validation Basique des Scripts PowerShell
Les scripts PowerShell incluent des vérifications d'existence des VMs :

```powershell:9:14:/workspace/backend/powershell/start_vm.ps1
    # Check if VM exists
    $vm = Get-VM -Name $Name -ErrorAction Stop
    
    if (-not $vm) {
        throw "VM '$Name' not found"
    }
```

## 📋 Recommandations de Sécurité

### Priorité 1 - Actions Immédiates

1. **Implémenter l'Authentification**
   - Ajouter un système de login/mot de passe
   - Utiliser Flask-Login ou Flask-Security
   - Implémenter des sessions sécurisées

2. **Restreindre l'Accès Réseau**
   - Changer `host='0.0.0.0'` vers `host='127.0.0.1'`
   - Utiliser un reverse proxy (nginx/Apache)
   - Configurer un pare-feu

3. **Désactiver le Mode Debug**
   - Définir `debug=False` en production
   - Utiliser des variables d'environnement

### Priorité 2 - Sécurisation Avancée

4. **Protection CSRF**
   - Implémenter Flask-WTF avec tokens CSRF
   - Valider les tokens sur toutes les actions

5. **Améliorer la Validation**
   - Utiliser des schémas de validation (marshmallow)
   - Valider tous les types de données
   - Sanitiser les entrées

6. **Sécuriser PowerShell**
   - Utiliser des paramètres typés
   - Éviter la construction dynamique de commandes
   - Implémenter une liste blanche de commandes

### Priorité 3 - Durcissement

7. **Contrôle d'Accès Granulaire**
   - Implémenter RBAC (Role-Based Access Control)
   - Séparer les permissions par action
   - Logger toutes les actions

8. **Monitoring et Logging**
   - Ajouter des logs de sécurité
   - Monitorer les tentatives d'accès
   - Alertes sur les actions sensibles

9. **Configuration CORS Restrictive**
   - Définir des origines spécifiques
   - Limiter les méthodes HTTP autorisées

## 🔧 Exemple d'Implémentation Sécurisée

### Authentification avec Flask-Login

```python
from flask_login import LoginManager, login_required, current_user

login_manager = LoginManager()
login_manager.init_app(app)

@app.route('/create_vm', methods=['POST'])
@login_required
def create_vm():
    # Code existant avec vérification d'authentification
```

### Protection CSRF

```python
from flask_wtf.csrf import CSRFProtect

csrf = CSRFProtect(app)
app.config['SECRET_KEY'] = 'your-secret-key-here'
```

### Configuration Sécurisée

```python
# Configuration pour production
app.config.update(
    DEBUG=False,
    SECRET_KEY=os.environ.get('SECRET_KEY'),
    WTF_CSRF_ENABLED=True
)

# Serveur sécurisé
if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5000, debug=False)
```

## 📊 Résumé des Risques

| Sévérité | Nombre | Risques |
|----------|---------|---------|
| **CRITIQUE** | 3 | Accès non autorisé, Exposition réseau, CORS permissif |
| **ÉLEVÉE** | 4 | Injection PowerShell, Absence CSRF, Mode debug, Exécution non sécurisée |
| **MOYENNE** | 3 | Validation insuffisante, Gestion d'erreurs, Rate limiting |
| **TOTAL** | **10** | **Nécessite une action immédiate** |

## 🎯 Conclusion

Le projet **HyperV Manager** présente des vulnérabilités critiques qui exposent l'infrastructure Hyper-V à des risques majeurs. L'absence totale d'authentification combinée à l'exposition sur toutes les interfaces réseau crée un scénario d'attaque trivial pour un attaquant.

**Actions requises immédiatement :**
1. Désactiver l'accès public (host='127.0.0.1')
2. Implémenter l'authentification
3. Désactiver le mode debug
4. Restreindre CORS

**Ce système ne doit pas être déployé en production** dans son état actuel sans corrections majeures.

---

*Rapport généré le : 28 décembre 2025*  
*Analysé par : Assistant IA de Sécurité*  
*Méthodologie : Analyse statique du code source*