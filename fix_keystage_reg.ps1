$mi02 = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB\VID_0944&PID_0219&MI_02\7&5E1D871&0&0002\Device Parameters'
$mi00 = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB\VID_0944&PID_0219&MI_00\7&5E1D871&0&0000\Device Parameters'

Write-Host 'Writing MIDI registration for MI_02...'
New-Item -Path "$mi02\Drivers" -Force | Out-Null
Set-ItemProperty -Path "$mi02\Drivers" -Name 'SubClasses' -Value 'midi' -Type String
New-Item -Path "$mi02\Drivers\midi" -Force | Out-Null
New-Item -Path "$mi02\Drivers\midi\wdmaud.drv" -Force | Out-Null
Set-ItemProperty -Path "$mi02\Drivers\midi\wdmaud.drv" -Name 'Driver' -Value 'wdmaud.drv' -Type String
Set-ItemProperty -Path "$mi02\Drivers\midi\wdmaud.drv" -Name 'Description' -Value 'KORG Keystage MIDI' -Type String
Write-Host 'MI_02 done.'

Write-Host 'Writing audio registration for MI_00...'
New-Item -Path "$mi00\Drivers" -Force | Out-Null
Set-ItemProperty -Path "$mi00\Drivers" -Name 'SubClasses' -Value 'wave,midi,mixer,aux' -Type String
New-Item -Path "$mi00\Drivers\wave" -Force | Out-Null
New-Item -Path "$mi00\Drivers\wave\wdmaud.drv" -Force | Out-Null
Set-ItemProperty -Path "$mi00\Drivers\wave\wdmaud.drv" -Name 'Driver' -Value 'wdmaud.drv' -Type String
Set-ItemProperty -Path "$mi00\Drivers\wave\wdmaud.drv" -Name 'Description' -Value 'KORG Keystage Audio' -Type String
New-Item -Path "$mi00\Drivers\midi" -Force | Out-Null
New-Item -Path "$mi00\Drivers\midi\wdmaud.drv" -Force | Out-Null
Set-ItemProperty -Path "$mi00\Drivers\midi\wdmaud.drv" -Name 'Driver' -Value 'wdmaud.drv' -Type String
Set-ItemProperty -Path "$mi00\Drivers\midi\wdmaud.drv" -Name 'Description' -Value 'KORG Keystage Audio' -Type String
Write-Host 'MI_00 done.'

Write-Host ''
Write-Host 'Verifying...'
Write-Host 'MI_02 Drivers\midi\wdmaud.drv:'
Get-ItemProperty "$mi02\Drivers\midi\wdmaud.drv" -ErrorAction SilentlyContinue | Select-Object Driver, Description
Write-Host 'MI_00 Drivers\wave\wdmaud.drv:'
Get-ItemProperty "$mi00\Drivers\wave\wdmaud.drv" -ErrorAction SilentlyContinue | Select-Object Driver, Description
