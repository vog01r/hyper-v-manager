$ErrorActionPreference = "Stop"

try {
    # Get all VMs
    $vms = Get-VM -ErrorAction Stop
    
    # Build array of VM objects
    $vmList = @()
    
    foreach ($vm in $vms) {
        try {
            # Get VM metrics
            $memory = $vm | Get-VMMemory
            
            # Calculate uptime
            $uptime = $null
            $uptimeString = "N/A"
            
            if ($vm.State -eq "Running" -and $vm.Uptime) {
                $uptimeObj = $vm.Uptime
                if ($uptimeObj.Days -gt 0) {
                    $uptimeString = "{0}d {1:D2}h {2:D2}m" -f $uptimeObj.Days, $uptimeObj.Hours, $uptimeObj.Minutes
                } elseif ($uptimeObj.Hours -gt 0) {
                    $uptimeString = "{0:D2}h {1:D2}m" -f $uptimeObj.Hours, $uptimeObj.Minutes
                } else {
                    $uptimeString = "{0:D2}m {1:D2}s" -f $uptimeObj.Minutes, $uptimeObj.Seconds
                }
            }
            
            # Get CPU usage (requires running state)
            $cpuUsage = "N/A"
            if ($vm.State -eq "Running") {
                $cpuUsage = "$($vm.CPUUsage)%"
            }
            
            $vmObj = @{
                Name = $vm.Name
                State = $vm.State.ToString()
                CPUUsage = $cpuUsage
                MemoryAssigned = [math]::Round($memory.Assigned / 1MB, 0)
                Uptime = $uptimeString
            }
            
            $vmList += $vmObj
        }
        catch {
            # If we can't get details for a VM, still include it with basic info
            $vmObj = @{
                Name = $vm.Name
                State = $vm.State.ToString()
                CPUUsage = "N/A"
                MemoryAssigned = "N/A"
                Uptime = "N/A"
            }
            
            $vmList += $vmObj
        }
    }
    
    # Return as JSON
    $result = @{
        success = $true
        vms = $vmList
    }
    
    $result | ConvertTo-Json -Depth 10
}
catch {
    $errorResult = @{
        success = $false
        error = $_.Exception.Message
        vms = @()
    }
    
    $errorResult | ConvertTo-Json
    exit 1
}

