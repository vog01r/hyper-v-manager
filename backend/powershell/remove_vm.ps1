<#
.SYNOPSIS
    Removes a Hyper-V virtual machine.

.DESCRIPTION
    This script stops (if running) and removes the specified VM.
    Note: This does not delete the VHD files.

.PARAMETER Name
    The name of the virtual machine to remove.

.EXAMPLE
    .\remove_vm.ps1 -Name "TestVM"
#>

param(
    [Parameter(Mandatory = $true, HelpMessage = "Name of the VM to remove")]
    [ValidateNotNullOrEmpty()]
    [string]$Name
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

try {
    # Verify VM exists
    $vm = Get-VM -Name $Name -ErrorAction Stop
    
    # Stop VM if running
    if ($vm.State -ne "Off") {
        Stop-VM -VM $vm -Force -ErrorAction Stop
        Start-Sleep -Seconds 2
    }
    
    # Remove the VM
    Remove-VM -VM $vm -Force -ErrorAction Stop
    
    # Return success response
    @{
        success = $true
        message = "Virtual machine '$Name' removed successfully"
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

