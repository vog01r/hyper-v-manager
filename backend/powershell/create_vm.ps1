param([string]$VMName = "TEST-VM")

$Base = "C:\hyperv-manager"
$VHD  = "$Base\VHDs"
$CFG  = "$Base\VMs"

New-Item -ItemType Directory $VHD,$CFG -Force | Out-Null

$vhdPath = "$VHD\$VMName.vhdx"
New-VHD -Path $vhdPath -SizeBytes 20GB -Dynamic | Out-Null
New-VM -Name $VMName -MemoryStartupBytes 1GB -Generation 2 -VHDPath $vhdPath -SwitchName "LabSwitch" -Path $CFG | Out-Null
Write-Output "VM $VMName créée"