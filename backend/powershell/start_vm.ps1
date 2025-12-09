<#
.SYNOPSIS
    Starts a Hyper-V virtual machine.

.DESCRIPTION
    This script starts the specified VM if it's not already running.

.PARAMETER Name
    The name of the virtual machine to start.

.EXAMPLE
    .\start_vm.ps1 -Name "TestVM"
#>

param(
    [Parameter(Mandatory = $true, HelpMessage = "Name of the VM to start")]
    [ValidateNotNullOrEmpty()]
    [string]$Name
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

try {
    # Verify VM exists
    $vm = Get-VM -Name $Name -ErrorAction Stop
    
    # Check if already running
    if ($vm.State -eq "Running") {
        @{
            success = $true
            message = "Virtual machine '$Name' is already running"
        } | ConvertTo-Json -Compress
        exit 0
    }
    
    # Start the VM
    Start-VM -VM $vm -ErrorAction Stop
    
    # Return success response
    @{
        success = $true
        message = "Virtual machine '$Name' started successfully"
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

