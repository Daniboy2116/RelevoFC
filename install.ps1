# Installs RelevoFC: copies bin\ to %ProgramFiles%\RelevoFC (elevated, so only admins can swap
# the DLL Explorer loads) and starts the agent at logon (scheduled task) and now, as the normal user.
# Not %LOCALAPPDATA%: Explorer fails to LoadLibrary from AppData on this build.
$ErrorActionPreference = 'Stop'
# From a clone the binaries are in bin\; in the downloaded zip they sit next to this script.
$src = if (Test-Path (Join-Path $PSScriptRoot 'bin' | Join-Path -ChildPath 'fc_hook.dll')) { Join-Path $PSScriptRoot 'bin' } else { $PSScriptRoot }
if (-not (Test-Path (Join-Path $src 'fc_hook.dll'))) { throw 'No encuentro fc_hook.dll. Extrae el ZIP completo antes de instalar.' }
$dst = Join-Path $env:ProgramFiles 'RelevoFC'
$hook = Join-Path $dst 'fc_hook.dll'
# Before the rename the project was "FastCopy": its task and folder must go, or Explorer would get two hooks.
$legacy = Join-Path $env:ProgramFiles 'FastCopy'

Get-Process fc_agent -ErrorAction SilentlyContinue | Stop-Process -Force
# Taken here, not in the elevated script: there it could be the admin who typed their password in UAC.
$user = "$env:USERDOMAIN\$env:USERNAME"
$loaded = (Get-Process explorer -ErrorAction SilentlyContinue).Modules | Where-Object { $_.ModuleName -eq 'fc_hook.dll' }

# A DLL loaded by Explorer can't be overwritten but can be renamed out of the way.
$copy = @"
`$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force '$dst' | Out-Null
if (Test-Path '$hook') { try { Remove-Item '$hook' } catch { Rename-Item '$hook' "fc_hook.old-`$([DateTime]::Now.Ticks).dll" } }
Get-ChildItem '$dst' -Filter 'fc_hook.old-*.dll' | ForEach-Object { try { Remove-Item `$_.FullName } catch {} }
Copy-Item '$src\fc_agent.exe', '$src\fc_hook.dll', '$src\RelevoFC.exe' '$dst' -Force
# From the downloaded zip they carry the internet mark: SmartScreen would block starting them.
Get-ChildItem '$dst' | Unblock-File
Unregister-ScheduledTask -TaskName 'FastCopyAgent' -Confirm:`$false -ErrorAction SilentlyContinue
# Registered elevated: unelevated it fails with "access denied" on some machines, e.g. over a task an admin created.
# A logon task, not HKCU\Run: on some machines Run entries start ~1 min after logon and ours was skipped.
`$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit 0 -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName 'RelevoFCAgent' -Force -Settings `$settings ``
    -Action (New-ScheduledTaskAction -Execute '$dst\fc_agent.exe') ``
    -Trigger (New-ScheduledTaskTrigger -AtLogOn -User '$user') ``
    -Principal (New-ScheduledTaskPrincipal -UserId '$user' -LogonType Interactive -RunLevel Limited) | Out-Null
# The old DLL may still be loaded in Explorer: whatever can't go now goes on the next install or uninstall.
if (Test-Path '$legacy') { Remove-Item '$legacy' -Recurse -Force -ErrorAction SilentlyContinue }
exit 0  # a silenced error above would otherwise still make the exit code 1
"@
$p = Start-Process powershell -Verb RunAs -Wait -PassThru -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', $copy
if ($p.ExitCode -ne 0 -or -not (Test-Path $hook)) { throw "La copia a $dst falló (código $($p.ExitCode))." }

foreach ($name in 'RelevoFCAgent', 'FastCopyAgent') {
    Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' $name -ErrorAction SilentlyContinue
}

if ($loaded) {
    Write-Host 'Reiniciando el Explorador para cargar la nueva versión...'
    Stop-Process -Name explorer -Force
    Start-Sleep 3
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
}
# Through the task, not Start-Process: it runs as the normal user even if this script was run as admin.
# If this user may not start the admin-registered task, start the agent directly: it runs at logon anyway.
try { Start-ScheduledTask -TaskName 'RelevoFCAgent' } catch { Start-Process "$dst\fc_agent.exe" }
Write-Host "RelevoFC instalado en $dst"
