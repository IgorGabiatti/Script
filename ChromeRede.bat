@echo off
rem ======================================================================================
rem   Configuracao de rede para computadores fora de Dominio (arquivo unico) 
rem   1) Define a pagina inicial do Chrome, Edge e Firefox e ajusta atalhos
rem   2) Instala a tarefadesautentica-rede (release/renew no boot)
rem ======================================================================================

:: Troque pelo endereco que voce precisa
set URL=http://rede.ufn.edu.br

echo.
echo ===== [1/2] Pagina inicial dos navegadores =====

:: ===== GOOGLE CHROME =====
reg add "HKLM\SOFTWARE\Policies\Google\Chrome" /v RestoreOnStartup /t REG_DWORD /d 4 /f
reg add "HKLM\SOFTWARE\Policies\Google\Chrome\RestoreOnStartupURLs" /v 1 /t REG_SZ /d "%URL%" /f

:: ===== MICROSOFT EDGE =====
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v RestoreOnStartup /t REG_DWORD /d 4 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge\RestoreOnStartupURLs" /v 1 /t REG_SZ /d "%URL%" /f

:: ===== MOZILLA FIREFOX =====
reg add "HKLM\SOFTWARE\Policies\Mozilla\Firefox\Homepage" /v URL /t REG_SZ /d "%URL%" /f
reg add "HKLM\SOFTWARE\Policies\Mozilla\Firefox\Homepage" /v StartPage /t REG_SZ /d "homepage" /f
reg add "HKLM\SOFTWARE\Policies\Mozilla\Firefox\Homepage" /v Locked /t REG_DWORD /d 1 /f

:: ===== ATALHOS (Area de Trabalho, Menu Iniciar e Barra de Tarefas) =====
:: Adiciona a URL no destino dos atalhos do Chrome, Edge e Firefox,
:: preservando argumentos existentes (ex.: --profile-directory) e sem duplicar.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$u=$env:URL; $sh=New-Object -ComObject WScript.Shell; $dirs=@([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('CommonDesktopDirectory'),[Environment]::GetFolderPath('StartMenu'),[Environment]::GetFolderPath('CommonStartMenu'),(Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar')); foreach($d in $dirs){ if($d -and (Test-Path $d)){ Get-ChildItem $d -Filter *.lnk -Recurse -ErrorAction SilentlyContinue | ForEach-Object { $l=$sh.CreateShortcut($_.FullName); $t=[IO.Path]::GetFileName($l.TargetPath).ToLower(); if(@('chrome.exe','msedge.exe','firefox.exe') -contains $t){ if(-not $l.Arguments.Contains($u)){ $l.Arguments=(($l.Arguments+' '+$u).Trim()); $l.Save(); Write-Host ('Atalho atualizado: '+$_.FullName) } } } } }"

echo.
echo ===== [2/2] Tarefa desautentica-rede =====
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$c = Get-Content -LiteralPath '%~f0' -Raw; Invoke-Expression ($c -split '#PS_INICIO#\r?\n')[-1]"
set ERRO_TAREFA=%errorlevel%

echo.
if "%ERRO_TAREFA%"=="0" (
    echo Tudo aplicado. Feche e abra os navegadores para testar.
) else (
    echo Politicas e atalhos aplicados, mas a instalacao da tarefa FALHOU. Veja a mensagem acima.
)
pause
exit /b %ERRO_TAREFA%

rem ---------------------------------------------------------------------
rem  Abaixo esta o codigo PowerShell lido pelo proprio arquivo.
rem  Nao altere nem remova a linha marcadora seguinte.
rem ---------------------------------------------------------------------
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
