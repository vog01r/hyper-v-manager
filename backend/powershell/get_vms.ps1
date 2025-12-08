<#
.SYNOPSIS
    Retrieves information about all Hyper-V virtual machines.

.DESCRIPTION
    This script queries all VMs and returns their status including name, state,
    CPU usage, memory assignment, and uptime in JSON format.

.EXAMPLE
    .\get_vms.ps1
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

try {
    # Get all virtual machines
    $vms = Get-VM -ErrorAction Stop
    
    # Build VM list
    $vmList = @()
    
    foreach ($vm in $vms) {
        try {
            $memory = Get-VMMemory -VM $vm
            
            # Calculate uptime for running VMs
            $uptimeString = "N/A"
            if ($vm.State -eq "Running" -and $vm.Uptime) {
                $uptime = $vm.Uptime
                if ($uptime.Days -gt 0) {
                    $uptimeString = "{0}d {1:D2}h {2:D2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes
                }
                elseif ($uptime.Hours -gt 0) {
                    $uptimeString = "{0:D2}h {1:D2}m" -f $uptime.Hours, $uptime.Minutes
                }
                else {
                    $uptimeString = "{0:D2}m {1:D2}s" -f $uptime.Minutes, $uptime.Seconds
                }
            }
            
            # Get CPU usage for running VMs
            $cpuUsage = "N/A"
            if ($vm.State -eq "Running" -and $null -ne $vm.CPUUsage) {
                $cpuUsage = "{0}%" -f $vm.CPUUsage
            }
            
            # Build VM object
            $vmList += @{
                Name           = $vm.Name
                State          = $vm.State.ToString()
                CPUUsage       = $cpuUsage
                MemoryAssigned = [math]::Round($memory.Assigned / 1MB, 0)
                Uptime         = $uptimeString
            }
        }
        catch {
            # Include VM with basic info if detailed metrics fail
            $vmList += @{
                Name           = $vm.Name
                State          = $vm.State.ToString()
                CPUUsage       = "N/A"
                MemoryAssigned = "N/A"
                Uptime         = "N/A"
            }
        }
    }
    
    # Return success response
    @{
        success = $true
        vms     = $vmList
    } | ConvertTo-Json -Depth 10 -Compress
    
    exit 0
}
catch {
    # Return error response
    @{
        success = $false
        error   = $_.Exception.Message
        vms     = @()
    } | ConvertTo-Json -Compress
    
    exit 1
}

