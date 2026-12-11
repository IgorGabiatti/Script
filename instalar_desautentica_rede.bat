@echo off
rem Instala a tarefa UFN-desautentica-rede. Executar como administrador, com a maquina descongelada.
echo %date% %time% inicio >> "C:\Windows\Temp\ufn-instala.log"
fltmc >nul 2>&1
if errorlevel 1 (
    echo ERRO: execute este arquivo como administrador. >> "C:\Windows\Temp\ufn-instala.log"
    exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$c = Get-Content -LiteralPath '%~f0' -Raw; Invoke-Expression ($c -split '#PS_INICIO#\r?\n')[-1]" >> "C:\Windows\Temp\ufn-instala.log" 2>&1
set RC=%errorlevel%
echo %date% %time% codigo %RC% >> "C:\Windows\Temp\ufn-instala.log"
exit /b %RC%
#PS_INICIO#
$ErrorActionPreference = 'Stop'
try {
New-Item -ItemType Directory -Force -Path 'C:\ProgramData\UFN' | Out-Null
Set-Content -Path 'C:\ProgramData\UFN\desautentica-rede.ps1' -Encoding UTF8 -Value @'
# Equipamento com Deep Freeze: devolve o IP ao DHCP no boot, o que apaga o login
# do portal de visitantes no FortiGate. Espera a concessao antes de devolver.
$fim = (Get-Date).AddMinutes(5)
do {
    $ip = Get-NetIPAddress -AddressFamily IPv4 -PrefixOrigin Dhcp -ErrorAction SilentlyContinue |
          Where-Object { $_.AddressState -eq 'Preferred' }
    if ($ip) { break }
    Start-Sleep -Seconds 2
} while ((Get-Date) -lt $fim)
$antes = ($ip.IPAddress -join ',')
ipconfig /release | Out-Null
ipconfig /renew | Out-Null
eventcreate /T INFORMATION /ID 100 /L APPLICATION /SO UFN-rede /D "release/renew feito; IP antes: $antes" | Out-Null
'@
$a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -ExecutionPolicy Bypass -File C:\ProgramData\UFN\desautentica-rede.ps1'
$t = New-ScheduledTaskTrigger -AtStartup
Register-ScheduledTask -TaskName 'UFN-desautentica-rede' -Action $a -Trigger $t -User 'SYSTEM' -RunLevel Highest -Force | Format-List TaskName,State
Get-Content 'C:\ProgramData\UFN\desautentica-rede.ps1' | Measure-Object -Line | Format-List Lines
} catch {
    Write-Host "ERRO: $_"
    exit 1
}
