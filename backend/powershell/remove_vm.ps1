param([string]$VMName)
Stop-VM -Name $VMName -Force -ErrorAction SilentlyContinue
Remove-VM -Name $VMName -Force -ErrorAction SilentlyContinue
Remove-Item "C:\hyperv-manager\VHDs\$VMName.vhdx" -Force -ErrorAction SilentlyContinue