$path = 'HKLM:\SYSTEM\CurrentControlSet\Control\SafeBoot\Network'

#Audio
$audiopath = Join-Path -Path $PSScriptRoot -ChildPath SoundInSafeMode\GetSafeModeSound.BAT
Start-Process $audiopath

#bluetooth
$list = new-object system.collections.arraylist
Get-Service | Where-Object {$_.DisplayName -like '*bluetooth*' -or $_.Name -like '*bth*'}  | select * | foreach{$list.Add($_)} -EA SilentlyContinue #;foreach($s in $_.RequiredServices){$list.Add($s)}}
foreach ($reg in $list){
Write-Host $reg
$regpath = Join-Path -Path $path -Childpath $reg.Name 
New-Item -Path $regpath -Value "Service" -EA SilentlyContinue
}
$list = new-object system.collections.arraylist
Get-WmiObject Win32_PnPSignedDriver | Where-Object { $_.DeviceName -like '*bluetooth*' }  | select * | foreach{$list.Add($_)} -EA SilentlyContinue
foreach ($reg in $list){
Write-Host $reg
$regpath = Join-Path -Path $path -Childpath $reg.ClassGuid 
New-Item -Path $regpath -Value "Bluetooth" -EA SilentlyContinue
}

#hyper-v
$list = new-object system.collections.arraylist
Get-Service | Where-Object {$_.DisplayName -like '*Hyper-V*' -or $_.Name -eq 'HvHost' }  | select * | foreach{$list.Add($_)} -EA SilentlyContinue #;foreach($s in $_.RequiredServices){$list.Add($s)}}
foreach ($reg in $list){
Write-Host $reg
$regpath = Join-Path -Path $path -Childpath $reg.Name 
New-Item -Path $regpath -Value "Service" -EA SilentlyContinue
}

#office
$list = new-object system.collections.arraylist
Get-Service | Where-Object {$_.Name -eq 'sppsvc' }  | select * | foreach{$list.Add($_)} -EA SilentlyContinue #;foreach($s in $_.RequiredServices){$list.Add($s)}}
foreach ($reg in $list){
Write-Host $reg
$regpath = Join-Path -Path $path -Childpath $reg.Name 
New-Item -Path $regpath -Value "Service" -EA SilentlyContinue
}

#monitors
$list = new-object system.collections.arraylist
Get-WmiObject Win32_PnPSignedDriver | Where-Object { $_.DeviceName -like '*pnp monitor*' }  | select * | foreach{$list.Add($_)} -EA SilentlyContinue
foreach ($reg in $list){
Write-Host $reg
$regpath = Join-Path -Path $path -Childpath $reg.ClassGuid 
New-Item -Path $regpath -Value "Displays" -EA SilentlyContinue
}

#keyboard mediakeys
$list = new-object system.collections.arraylist
Get-Service | Where-Object {$_.Name -eq 'hidserv' }  | select * | foreach{$list.Add($_)} -EA SilentlyContinue
foreach ($reg in $list){
Write-Host $reg
$regpath = Join-Path -Path $path -Childpath $reg.Name 
New-Item -Path $regpath -Value "Service" -EA SilentlyContinue
}
#Get-WmiObject Win32_PnPSignedDriver | Where-Object { $_.FriendlyName -like '*Hyper-V*' }
# Where-Object { $_.Name -like '*$val*' } | select PNPClass, ClassGuid