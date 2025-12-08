// API Base URL
const API_BASE_URL = 'http://localhost:5000';

// DOM Elements
const createVmForm = document.getElementById('createVmForm');
const refreshBtn = document.getElementById('refreshBtn');
const vmTableBody = document.getElementById('vmTableBody');
const messageDiv = document.getElementById('message');

// Initialize: Load VMs on page load
document.addEventListener('DOMContentLoaded', () => {
    loadVMs();
});

// Load VMs from API
async function loadVMs() {
    try {
        vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">Chargement...</td></tr>';
        
        const response = await fetch(`${API_BASE_URL}/vms`);
        const result = await response.json();
        
        if (result.success && result.data && result.data.vms) {
            displayVMs(result.data.vms);
        } else {
            showMessage('Erreur lors du chargement des VMs: ' + (result.error || 'Erreur inconnue'), 'error');
            vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">Aucune VM trouvée</td></tr>';
        }
    } catch (error) {
        showMessage('Erreur de connexion au serveur: ' + error.message, 'error');
        vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">Erreur de connexion</td></tr>';
    }
}

// Display VMs in table
function displayVMs(vms) {
    if (vms.length === 0) {
        vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">Aucune VM trouvée</td></tr>';
        return;
    }
    
    vmTableBody.innerHTML = '';
    
    vms.forEach(vm => {
        const row = document.createElement('tr');
        
        // State badge class
        const stateClass = getStateClass(vm.State);
        
        row.innerHTML = `
            <td><strong>${escapeHtml(vm.Name)}</strong></td>
            <td><span class="state-badge state-${stateClass}">${escapeHtml(vm.State)}</span></td>
            <td>${escapeHtml(vm.CPUUsage || 'N/A')}</td>
            <td>${escapeHtml(vm.MemoryAssigned || 'N/A')}</td>
            <td>${escapeHtml(vm.Uptime || 'N/A')}</td>
            <td class="actions">
                ${vm.State === 'Off' || vm.State === 'OffCritical' ? 
                    `<button class="btn btn-success" onclick="startVM('${escapeHtml(vm.Name)}')">Démarrer</button>` : 
                    `<button class="btn btn-warning" onclick="stopVM('${escapeHtml(vm.Name)}')">Arrêter</button>`
                }
                <button class="btn btn-danger" onclick="removeVM('${escapeHtml(vm.Name)}')">Supprimer</button>
            </td>
        `;
        
        vmTableBody.appendChild(row);
    });
}

// Get state class for badge styling
function getStateClass(state) {
    const stateLower = (state || '').toLowerCase();
    if (stateLower.includes('running')) return 'running';
    if (stateLower.includes('off')) return 'off';
    if (stateLower.includes('paused')) return 'paused';
    return 'other';
}

// Create VM form handler
createVmForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    
    const formData = {
        name: document.getElementById('vmName').value.trim(),
        memoryMB: parseInt(document.getElementById('memoryMB').value),
        cpuCount: parseInt(document.getElementById('cpuCount').value),
        diskGB: parseInt(document.getElementById('diskGB').value),
        switchName: document.getElementById('switchName').value.trim()
    };
    
    // Validation
    if (!formData.name) {
        showMessage('Le nom de la VM est requis', 'error');
        return;
    }
    
    if (formData.memoryMB < 512) {
        showMessage('La mémoire doit être d\'au moins 512 MB', 'error');
        return;
    }
    
    try {
        showMessage('Création de la VM en cours...', 'info');
        
        const response = await fetch(`${API_BASE_URL}/create_vm`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(formData)
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM créée avec succès!', 'success');
            createVmForm.reset();
            // Reload VM list after a short delay
            setTimeout(() => {
                loadVMs();
            }, 1000);
        } else {
            showMessage('Erreur: ' + (result.error || 'Erreur inconnue'), 'error');
        }
    } catch (error) {
        showMessage('Erreur de connexion: ' + error.message, 'error');
    }
});

// Start VM
async function startVM(vmName) {
    if (!confirm(`Voulez-vous démarrer la VM "${vmName}"?`)) {
        return;
    }
    
    try {
        showMessage('Démarrage de la VM...', 'info');
        
        const response = await fetch(`${API_BASE_URL}/start_vm`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ name: vmName })
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM démarrée avec succès!', 'success');
            setTimeout(() => {
                loadVMs();
            }, 1000);
        } else {
            showMessage('Erreur: ' + (result.error || 'Erreur inconnue'), 'error');
        }
    } catch (error) {
        showMessage('Erreur de connexion: ' + error.message, 'error');
    }
}

// Stop VM
async function stopVM(vmName) {
    if (!confirm(`Voulez-vous arrêter la VM "${vmName}"?`)) {
        return;
    }
    
    try {
        showMessage('Arrêt de la VM...', 'info');
        
        const response = await fetch(`${API_BASE_URL}/stop_vm`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ name: vmName })
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM arrêtée avec succès!', 'success');
            setTimeout(() => {
                loadVMs();
            }, 1000);
        } else {
            showMessage('Erreur: ' + (result.error || 'Erreur inconnue'), 'error');
        }
    } catch (error) {
        showMessage('Erreur de connexion: ' + error.message, 'error');
    }
}

// Remove VM
async function removeVM(vmName) {
    if (!confirm(`ATTENTION: Voulez-vous vraiment supprimer la VM "${vmName}"?\nCette action est irréversible!`)) {
        return;
    }
    
    try {
        showMessage('Suppression de la VM...', 'info');
        
        const response = await fetch(`${API_BASE_URL}/remove_vm`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ name: vmName })
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM supprimée avec succès!', 'success');
            setTimeout(() => {
                loadVMs();
            }, 1000);
        } else {
            showMessage('Erreur: ' + (result.error || 'Erreur inconnue'), 'error');
        }
    } catch (error) {
        showMessage('Erreur de connexion: ' + error.message, 'error');
    }
}

// Refresh button handler
refreshBtn.addEventListener('click', () => {
    loadVMs();
    showMessage('Liste des VMs actualisée', 'info');
});

// Show message helper
function showMessage(text, type) {
    messageDiv.textContent = text;
    messageDiv.className = `message ${type}`;
    
    // Auto-hide success/info messages after 5 seconds
    if (type === 'success' || type === 'info') {
        setTimeout(() => {
            messageDiv.className = 'message';
        }, 5000);
    }
}

// Escape HTML to prevent XSS
function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

