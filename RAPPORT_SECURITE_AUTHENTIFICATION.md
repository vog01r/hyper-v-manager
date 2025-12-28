# Rapport de Sécurité - Authentification et Autorisation
## Hyper-V Manager

**Date d'analyse :** 28 décembre 2025  
**Repository :** vog01r/hyper-v-manager  
**Branche :** main  

---

## 🔍 Résumé Exécutif

Cette analyse révèle des **failles de sécurité critiques** dans l'application Hyper-V Manager. L'application ne dispose d'**aucun mécanisme d'authentification ou d'autorisation**, exposant des fonctionnalités administratives critiques sans protection.

### ⚠️ Niveau de Risque : **CRITIQUE**

---

## 📋 Analyse Détaillée

### 1. 🚨 ABSENCE TOTALE D'AUTHENTIFICATION

#### Backend (Flask)
- **Aucun système d'authentification** implémenté
- **Aucune vérification d'identité** sur les endpoints
- **Accès libre** à toutes les fonctionnalités administratives

```python
# Exemple d'endpoint non protégé
@app.route('/create_vm', methods=['POST'])
def create_vm():
    # Aucune vérification d'authentification
    data = request.json
    # Traitement direct sans contrôle d'accès
```

#### Frontend (JavaScript)
- **Aucune gestion de session** utilisateur
- **Pas de tokens d'authentification**
- **Interface accessible** sans restriction

### 2. 🔓 ABSENCE D'AUTORISATION

#### Contrôles d'Accès
- **Aucun contrôle de permissions** sur les opérations
- **Pas de rôles utilisateur** définis
- **Accès administrateur** pour tous les utilisateurs

#### Endpoints Critiques Non Protégés
| Endpoint | Méthode | Risque | Description |
|----------|---------|---------|-------------|
| `/create_vm` | POST | **CRITIQUE** | Création de VM sans autorisation |
| `/remove_vm` | POST | **CRITIQUE** | Suppression de VM sans contrôle |
| `/start_vm` | POST | **ÉLEVÉ** | Démarrage de VM non autorisé |
| `/stop_vm` | POST | **ÉLEVÉ** | Arrêt de VM non contrôlé |
| `/vms` | GET | **MOYEN** | Énumération des VM |

### 3. 🛡️ VALIDATION DES ENTRÉES

#### Points Positifs
- ✅ Validation basique des champs requis
- ✅ Échappement HTML dans le frontend (`escapeHtml()`)
- ✅ Paramètres typés dans les scripts PowerShell

#### Faiblesses Identifiées
- ❌ **Injection de commandes PowerShell** possible
- ❌ **Validation insuffisante** des chemins de fichiers
- ❌ **Pas de sanitisation** des noms de VM

```python
# Vulnérabilité d'injection potentielle
def escape_ps_value(value):
    if isinstance(value, str):
        escaped = value.replace("'", "''")
        return f"'{escaped}'"
    return str(value)
```

### 4. 🔧 SÉCURITÉ DES SCRIPTS POWERSHELL

#### Configuration de Sécurité
- ⚠️ **ExecutionPolicy Bypass** utilisé systématiquement
- ⚠️ **Privilèges élevés** requis pour Hyper-V
- ⚠️ **Timeout de 60 secondes** peut être insuffisant

```python
cmd = [
    'powershell.exe',
    '-ExecutionPolicy', 'Bypass',  # Contourne les politiques de sécurité
    '-File', script_path
] + list(args)
```

#### Scripts PowerShell
- ✅ **Gestion d'erreurs** appropriée
- ✅ **Validation des paramètres** dans les scripts
- ✅ **Sortie JSON structurée**

### 5. 🌐 CONFIGURATION RÉSEAU

#### CORS
- ⚠️ **CORS activé** pour tous les domaines
- ⚠️ **Pas de restriction d'origine** spécifiée

```python
CORS(app)  # Permet l'accès depuis n'importe quel domaine
```

#### WebSocket
- ⚠️ **cors_allowed_origins="*"** - Accès non restreint
- ⚠️ **Streaming de données** sans authentification

---

## 🚨 Vulnérabilités Critiques Identifiées

### 1. **Accès Non Autorisé aux Ressources**
- **Impact :** Contrôle total des VM Hyper-V
- **Probabilité :** Très élevée
- **Exploitation :** Accès direct aux endpoints

### 2. **Injection de Commandes PowerShell**
- **Impact :** Exécution de code arbitraire
- **Probabilité :** Élevée
- **Exploitation :** Noms de VM malveillants

### 3. **Énumération des Ressources**
- **Impact :** Découverte de l'infrastructure
- **Probabilité :** Très élevée
- **Exploitation :** Endpoint `/vms` non protégé

### 4. **Déni de Service**
- **Impact :** Indisponibilité du service
- **Probabilité :** Élevée
- **Exploitation :** Création/suppression massive de VM

---

## 🛠️ Recommandations de Sécurisation

### 1. **PRIORITÉ CRITIQUE - Authentification**

#### Implémentation Recommandée
```python
# Exemple d'authentification JWT
from flask_jwt_extended import JWTManager, create_access_token, verify_jwt_in_request

app.config['JWT_SECRET_KEY'] = 'votre-clé-secrète-forte'
jwt = JWTManager(app)

@app.route('/login', methods=['POST'])
def login():
    # Vérification des identifiants
    username = request.json.get('username')
    password = request.json.get('password')
    
    if verify_credentials(username, password):
        access_token = create_access_token(identity=username)
        return jsonify(access_token=access_token)
    
    return jsonify(message='Identifiants invalides'), 401

# Décorateur pour protéger les endpoints
def require_auth(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        verify_jwt_in_request()
        return f(*args, **kwargs)
    return decorated_function
```

### 2. **PRIORITÉ CRITIQUE - Autorisation**

#### Système de Rôles
```python
# Définition des rôles
ROLES = {
    'admin': ['create_vm', 'remove_vm', 'start_vm', 'stop_vm', 'view_vm'],
    'operator': ['start_vm', 'stop_vm', 'view_vm'],
    'viewer': ['view_vm']
}

def require_permission(permission):
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            current_user = get_jwt_identity()
            user_role = get_user_role(current_user)
            
            if permission not in ROLES.get(user_role, []):
                return jsonify(message='Accès refusé'), 403
                
            return f(*args, **kwargs)
        return decorated_function
    return decorator
```

### 3. **PRIORITÉ ÉLEVÉE - Validation Renforcée**

#### Sanitisation des Entrées
```python
import re

def validate_vm_name(name):
    # Autoriser uniquement les caractères alphanumériques et tirets
    if not re.match(r'^[a-zA-Z0-9\-_]{1,64}$', name):
        raise ValueError('Nom de VM invalide')
    return name

def validate_file_path(path):
    # Vérifier que le chemin est dans un répertoire autorisé
    allowed_dirs = [ISO_DIR]
    abs_path = os.path.abspath(path)
    
    if not any(abs_path.startswith(os.path.abspath(d)) for d in allowed_dirs):
        raise ValueError('Chemin de fichier non autorisé')
    
    return abs_path
```

### 4. **PRIORITÉ ÉLEVÉE - Sécurisation PowerShell**

#### Exécution Sécurisée
```python
def run_powershell_script_secure(script_name, *args):
    # Validation du nom de script
    allowed_scripts = [
        'create_vm.ps1', 'start_vm.ps1', 'stop_vm.ps1',
        'remove_vm.ps1', 'get_vms.ps1'
    ]
    
    if script_name not in allowed_scripts:
        raise ValueError('Script non autorisé')
    
    # Validation et échappement des arguments
    safe_args = []
    for arg in args:
        if not isinstance(arg, (str, int, float)):
            raise ValueError('Type d\'argument non autorisé')
        
        # Échappement strict pour PowerShell
        if isinstance(arg, str):
            # Supprimer les caractères dangereux
            safe_arg = re.sub(r'[;&|`$(){}[\]<>]', '', str(arg))
            safe_args.append(safe_arg)
        else:
            safe_args.append(str(arg))
    
    # Exécution avec contraintes de sécurité
    script_path = os.path.join(POWERSHELL_DIR, script_name)
    cmd = [
        'powershell.exe',
        '-ExecutionPolicy', 'RemoteSigned',  # Plus restrictif que Bypass
        '-NoProfile',  # Éviter le chargement de profils
        '-File', script_path
    ] + safe_args
    
    # Limitation des ressources
    result = subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        timeout=30,  # Timeout réduit
        env={'PATH': os.environ['PATH']}  # Environnement limité
    )
    
    return result
```

### 5. **PRIORITÉ MOYENNE - Configuration Réseau**

#### CORS Sécurisé
```python
from flask_cors import CORS

# Configuration CORS restrictive
CORS(app, origins=['https://votre-domaine.com'], 
     methods=['GET', 'POST'], 
     allow_headers=['Content-Type', 'Authorization'])
```

#### WebSocket Sécurisé
```python
# Configuration SocketIO sécurisée
socketio = SocketIO(app, 
                   cors_allowed_origins=['https://votre-domaine.com'],
                   async_mode='threading')
```

### 6. **PRIORITÉ MOYENNE - Logging et Monitoring**

#### Audit des Opérations
```python
import logging
from datetime import datetime

# Configuration du logging
logging.basicConfig(
    filename='hyperv_manager.log',
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)

def log_operation(user, operation, vm_name, success, details=None):
    log_entry = {
        'timestamp': datetime.utcnow().isoformat(),
        'user': user,
        'operation': operation,
        'vm_name': vm_name,
        'success': success,
        'details': details
    }
    
    if success:
        logging.info(f"Operation successful: {log_entry}")
    else:
        logging.warning(f"Operation failed: {log_entry}")
```

---

## 📊 Plan de Remédiation

### Phase 1 - Sécurisation Critique (1-2 semaines)
1. **Implémentation de l'authentification JWT**
2. **Mise en place du système d'autorisation**
3. **Sécurisation des endpoints critiques**

### Phase 2 - Renforcement (2-3 semaines)
1. **Validation renforcée des entrées**
2. **Sécurisation des scripts PowerShell**
3. **Configuration CORS restrictive**

### Phase 3 - Monitoring (1 semaine)
1. **Implémentation du logging**
2. **Mise en place d'alertes**
3. **Tests de sécurité**

---

## 🔍 Tests de Sécurité Recommandés

### 1. Tests d'Authentification
- Tentatives d'accès sans token
- Validation des tokens expirés
- Tests de force brute

### 2. Tests d'Autorisation
- Élévation de privilèges
- Accès inter-utilisateurs
- Bypass des contrôles

### 3. Tests d'Injection
- Injection PowerShell
- Injection de chemins
- Caractères spéciaux

---

## 📝 Conclusion

L'application Hyper-V Manager présente des **vulnérabilités critiques** qui exposent l'infrastructure Hyper-V à des risques majeurs. L'absence totale d'authentification et d'autorisation constitue une faille de sécurité inacceptable pour un outil d'administration.

**Actions immédiates requises :**
1. 🚨 **Désactiver l'accès public** à l'application
2. 🔐 **Implémenter l'authentification** avant toute utilisation
3. 🛡️ **Mettre en place les contrôles d'accès**
4. 📋 **Effectuer un audit de sécurité complet**

**Temps estimé pour la sécurisation complète :** 4-6 semaines avec une équipe dédiée.

---

*Ce rapport a été généré par l'analyse automatisée du code source. Il est recommandé de compléter cette analyse par des tests de pénétration et un audit de sécurité manuel.*