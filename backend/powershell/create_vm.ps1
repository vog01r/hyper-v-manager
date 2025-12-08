<#
.SYNOPSIS
    Creates a new Hyper-V virtual machine with specified configuration.

.DESCRIPTION
    This script creates a Generation 2 Hyper-V VM with dynamic VHDX disk,
    configures CPU and memory, and connects it to a virtual switch.

.PARAMETER Name
    The name of the virtual machine to create.

.PARAMETER MemoryMB
    Amount of memory in megabytes (minimum 512 MB).

.PARAMETER CPUCount
    Number of virtual processors (minimum 1).

.PARAMETER DiskGB
    Size of the virtual hard disk in gigabytes (minimum 1 GB).
    The disk will be created as a dynamically expanding VHDX.

.PARAMETER SwitchName
    Name of the virtual switch to connect the VM to.

.EXAMPLE
    .\create_vm.ps1 -Name "TestVM" -MemoryMB 2048 -CPUCount 2 -DiskGB 40 -SwitchName "Default Switch"
#>

param(
    [Parameter(Mandatory = $true, HelpMessage = "Name of the virtual machine")]
    [ValidateNotNullOrEmpty()]
    [ValidateLength(1, 64)]
    [ValidatePattern('^[a-zA-Z0-9_\-\.]+$')]
    [string]$Name,
    
    [Parameter(Mandatory = $true, HelpMessage = "Memory in MB (minimum 512)")]
    [ValidateRange(512, 1048576)]
    [int]$MemoryMB,
    
    [Parameter(Mandatory = $true, HelpMessage = "Number of CPUs (minimum 1)")]
    [ValidateRange(1, 240)]
    [int]$CPUCount,
    
    [Parameter(Mandatory = $true, HelpMessage = "Disk size in GB (minimum 1)")]
    [ValidateRange(1, 64000)]
    [int]$DiskGB,
    
    [Parameter(Mandatory = $true, HelpMessage = "Virtual switch name")]
    [ValidateNotNullOrEmpty()]
    [string]$SwitchName
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

try {
    # Verify VM doesn't already exist
    $existingVM = Get-VM -Name $Name -ErrorAction SilentlyContinue
    if ($existingVM) {
        throw "Virtual machine '$Name' already exists"
    }
    
    # Verify virtual switch exists
    $switch = Get-VMSwitch -Name $SwitchName -ErrorAction SilentlyContinue
    if (-not $switch) {
        throw "Virtual switch '$SwitchName' not found"
    }
    
    # Create new Generation 2 VM
    $newVM = New-VM -Name $Name `
        -MemoryStartupBytes ($MemoryMB * 1MB) `
        -Generation 2 `
        -ErrorAction Stop
    
    # Configure processor
    Set-VMProcessor -VM $newVM -Count $CPUCount -ErrorAction Stop
    
    # Create dynamic VHDX
    $vhdPath = Join-Path -Path $newVM.Path -ChildPath "$Name.vhdx"
    New-VHD -Path $vhdPath `
        -SizeBytes ($DiskGB * 1GB) `
        -Dynamic `
        -ErrorAction Stop | Out-Null
    
    # Attach VHDX to VM
    Add-VMHardDiskDrive -VM $newVM -Path $vhdPath -ErrorAction Stop
    
    # Connect to virtual switch
    Connect-VMNetworkAdapter -VM $newVM -SwitchName $SwitchName -ErrorAction Stop
    
    # Return success response
    @{
        success = $true
        message = "Virtual machine '$Name' created successfully"
        vmName  = $Name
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

