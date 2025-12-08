/**
 * Hyper-V Manager Frontend
 * Handles UI interactions and API communication
 */

'use strict';

// Configuration
const CONFIG = {
    API_BASE_URL: 'http://localhost:5000/api',
    REFRESH_INTERVAL: 30000, // 30 seconds
    MESSAGE_TIMEOUT: 5000 // 5 seconds
};

// DOM Elements
let elements = {};

// State
let refreshTimer = null;

/**
 * Initialize the application
 */
function init() {
    // Cache DOM elements
    elements = {
        createVmForm: document.getElementById('createVmForm'),
        refreshBtn: document.getElementById('refreshBtn'),
        vmTableBody: document.getElementById('vmTableBody'),
        messageDiv: document.getElementById('message')
    };
    
    // Attach event listeners
    if (elements.createVmForm) {
        elements.createVmForm.addEventListener('submit', handleCreateVM);
    }
    
    if (elements.refreshBtn) {
        elements.refreshBtn.addEventListener('click', () => {
            loadVMs();
            showMessage('VM list refreshed', 'info');
        });
    }
    
    // Initial load
    loadVMs();
    
    // Auto-refresh
    startAutoRefresh();
}

/**
 * Start automatic refresh timer
 */
function startAutoRefresh() {
    if (refreshTimer) {
        clearInterval(refreshTimer);
    }
    refreshTimer = setInterval(loadVMs, CONFIG.REFRESH_INTERVAL);
}

/**
 * Load VMs from API
 */
async function loadVMs() {
    try {
        if (elements.vmTableBody) {
            elements.vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">Loading...</td></tr>';
        }
        
        const response = await fetch(`${CONFIG.API_BASE_URL}/vms`);
        const result = await response.json();
        
        if (result.success && result.data && result.data.vms) {
            displayVMs(result.data.vms);
        } else {
            showMessage(`Error loading VMs: ${result.error || 'Unknown error'}`, 'error');
            if (elements.vmTableBody) {
                elements.vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">No VMs found</td></tr>';
            }
        }
    } catch (error) {
        showMessage(`Connection error: ${error.message}`, 'error');
        if (elements.vmTableBody) {
            elements.vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">Connection error</td></tr>';
        }
    }
}

/**
 * Display VMs in table
 * @param {Array} vms - Array of VM objects
 */
function displayVMs(vms) {
    if (!elements.vmTableBody) return;
    
    if (!Array.isArray(vms) || vms.length === 0) {
        elements.vmTableBody.innerHTML = '<tr><td colspan="6" class="loading">No VMs found</td></tr>';
        return;
    }
    
    elements.vmTableBody.innerHTML = '';
    
    vms.forEach(vm => {
        const row = document.createElement('tr');
        const stateClass = getStateClass(vm.State);
        
        row.innerHTML = `
            <td><strong>${escapeHtml(vm.Name)}</strong></td>
            <td><span class="state-badge state-${stateClass}">${escapeHtml(vm.State)}</span></td>
            <td>${escapeHtml(vm.CPUUsage || 'N/A')}</td>
            <td>${escapeHtml(vm.MemoryAssigned || 'N/A')} MB</td>
            <td>${escapeHtml(vm.Uptime || 'N/A')}</td>
            <td class="actions">
                ${vm.State === 'Off' || vm.State === 'OffCritical' ? 
                    `<button class="btn btn-success" onclick="startVM('${escapeHtml(vm.Name)}')">Start</button>` : 
                    `<button class="btn btn-warning" onclick="stopVM('${escapeHtml(vm.Name)}')">Stop</button>`
                }
                <button class="btn btn-danger" onclick="removeVM('${escapeHtml(vm.Name)}')">Delete</button>
            </td>
        `;
        
        elements.vmTableBody.appendChild(row);
    });
}

/**
 * Get CSS class for VM state
 * @param {string} state - VM state
 * @returns {string} CSS class name
 */
function getStateClass(state) {
    const stateLower = (state || '').toLowerCase();
    if (stateLower.includes('running')) return 'running';
    if (stateLower.includes('off')) return 'off';
    if (stateLower.includes('paused')) return 'paused';
    return 'other';
}

/**
 * Handle create VM form submission
 * @param {Event} event - Form submit event
 */
async function handleCreateVM(event) {
    event.preventDefault();
    
    const formData = {
        name: document.getElementById('vmName')?.value.trim() || '',
        memoryMB: parseInt(document.getElementById('memoryMB')?.value) || 0,
        cpuCount: parseInt(document.getElementById('cpuCount')?.value) || 0,
        diskGB: parseInt(document.getElementById('diskGB')?.value) || 0,
        switchName: document.getElementById('switchName')?.value.trim() || ''
    };
    
    // Client-side validation
    if (!formData.name) {
        showMessage('VM name is required', 'error');
        return;
    }
    
    if (formData.memoryMB < 512) {
        showMessage('Memory must be at least 512 MB', 'error');
        return;
    }
    
    if (formData.cpuCount < 1) {
        showMessage('CPU count must be at least 1', 'error');
        return;
    }
    
    if (formData.diskGB < 1) {
        showMessage('Disk size must be at least 1 GB', 'error');
        return;
    }
    
    if (!formData.switchName) {
        showMessage('Switch name is required', 'error');
        return;
    }
    
    try {
        showMessage('Creating VM...', 'info');
        
        const response = await fetch(`${CONFIG.API_BASE_URL}/vms`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(formData)
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM created successfully!', 'success');
            elements.createVmForm.reset();
            setTimeout(loadVMs, 1000);
        } else {
            showMessage(`Error: ${result.error || 'Unknown error'}`, 'error');
        }
    } catch (error) {
        showMessage(`Connection error: ${error.message}`, 'error');
    }
}

/**
 * Start a virtual machine
 * @param {string} vmName - Name of the VM
 */
async function startVM(vmName) {
    if (!confirm(`Start virtual machine "${vmName}"?`)) {
        return;
    }
    
    try {
        showMessage('Starting VM...', 'info');
        
        const response = await fetch(`${CONFIG.API_BASE_URL}/vms/${encodeURIComponent(vmName)}/start`, {
            method: 'POST'
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM started successfully!', 'success');
            setTimeout(loadVMs, 1000);
        } else {
            showMessage(`Error: ${result.error || 'Unknown error'}`, 'error');
        }
    } catch (error) {
        showMessage(`Connection error: ${error.message}`, 'error');
    }
}

/**
 * Stop a virtual machine
 * @param {string} vmName - Name of the VM
 */
async function stopVM(vmName) {
    if (!confirm(`Stop virtual machine "${vmName}"?`)) {
        return;
    }
    
    try {
        showMessage('Stopping VM...', 'info');
        
        const response = await fetch(`${CONFIG.API_BASE_URL}/vms/${encodeURIComponent(vmName)}/stop`, {
            method: 'POST'
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM stopped successfully!', 'success');
            setTimeout(loadVMs, 1000);
        } else {
            showMessage(`Error: ${result.error || 'Unknown error'}`, 'error');
        }
    } catch (error) {
        showMessage(`Connection error: ${error.message}`, 'error');
    }
}

/**
 * Remove a virtual machine
 * @param {string} vmName - Name of the VM
 */
async function removeVM(vmName) {
    if (!confirm(`WARNING: Delete virtual machine "${vmName}"?\nThis action cannot be undone!`)) {
        return;
    }
    
    try {
        showMessage('Deleting VM...', 'info');
        
        const response = await fetch(`${CONFIG.API_BASE_URL}/vms/${encodeURIComponent(vmName)}`, {
            method: 'DELETE'
        });
        
        const result = await response.json();
        
        if (result.success) {
            showMessage(result.data?.message || 'VM deleted successfully!', 'success');
            setTimeout(loadVMs, 1000);
        } else {
            showMessage(`Error: ${result.error || 'Unknown error'}`, 'error');
        }
    } catch (error) {
        showMessage(`Connection error: ${error.message}`, 'error');
    }
}

/**
 * Show message to user
 * @param {string} text - Message text
 * @param {string} type - Message type (success, error, info)
 */
function showMessage(text, type) {
    if (!elements.messageDiv) return;
    
    elements.messageDiv.textContent = text;
    elements.messageDiv.className = `message ${type}`;
    
    // Auto-hide success/info messages
    if (type === 'success' || type === 'info') {
        setTimeout(() => {
            if (elements.messageDiv) {
                elements.messageDiv.className = 'message';
            }
        }, CONFIG.MESSAGE_TIMEOUT);
    }
}

/**
 * Escape HTML to prevent XSS
 * @param {string} text - Text to escape
 * @returns {string} Escaped text
 */
function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// Initialize on DOM ready
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}

// Cleanup on page unload
window.addEventListener('beforeunload', () => {
    if (refreshTimer) {
        clearInterval(refreshTimer);
    }
});

