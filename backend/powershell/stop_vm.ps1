<#
.SYNOPSIS
    Stops a Hyper-V virtual machine.

.DESCRIPTION
    This script forcefully stops the specified VM if it's running.

.PARAMETER Name
    The name of the virtual machine to stop.

.EXAMPLE
    .\stop_vm.ps1 -Name "TestVM"
#>

param(
    [Parameter(Mandatory = $true, HelpMessage = "Name of the VM to stop")]
    [ValidateNotNullOrEmpty()]
    [string]$Name
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

try {
    # Verify VM exists
    $vm = Get-VM -Name $Name -ErrorAction Stop
    
    # Check if already stopped
    if ($vm.State -eq "Off") {
        @{
            success = $true
            message = "Virtual machine '$Name' is already stopped"
        } | ConvertTo-Json -Compress
        exit 0
    }
    
    # Stop the VM forcefully
    Stop-VM -VM $vm -Force -ErrorAction Stop
    
    # Return success response
    @{
        success = $true
        message = "Virtual machine '$Name' stopped successfully"
    } | ConvertTo-Json -Compress
    
    exit 0
}
catch {
    # Return error response
    @{
        success = $false
        error   = $_.Exception.Message
    } | ConvertTo-Json -Compress
    
    exit 1
}

