echo off
rem =====================================================================
rem  Remove tudo o que o configurar_rede_UFN.bat aplicou:
rem   1) Politicas de pagina inicial do Chrome, Edge e Firefox
rem   2) A URL adicionada nos atalhos dos navegadores
rem   3) A tarefa UFN-desautentica-rede e o script em C:\ProgramData\UFN
rem  Executar como administrador, com a maquina descongelada (Deep Freeze).
rem =====================================================================

fltmc >nul 2>&1
if errorlevel 1 (
    echo ERRO: execute este arquivo como administrador.
    pause
    exit /b 1
)

:: Use a MESMA URL que foi usada no configurar_rede_UFN.bat
set URL=http://rede.ufn.edu.br

echo.
echo ===== [1/3] Removendo politicas dos navegadores =====
:: Apaga so os valores criados pelo script; outras politicas sao mantidas.

:: ===== GOOGLE CHROME =====
reg delete "HKLM\SOFTWARE\Policies\Google\Chrome" /v RestoreOnStartup /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Google\Chrome\RestoreOnStartupURLs" /v 1 /f >nul 2>&1

:: ===== MICROSOFT EDGE =====
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v RestoreOnStartup /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge\RestoreOnStartupURLs" /v 1 /f >nul 2>&1

:: ===== MOZILLA FIREFOX =====
reg delete "HKLM\SOFTWARE\Policies\Mozilla\Firefox\Homepage" /v URL /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Mozilla\Firefox\Homepage" /v StartPage /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Mozilla\Firefox\Homepage" /v Locked /f >nul 2>&1

:: Apaga as chaves que ficaram vazias (nao apaga se ainda tiverem algo)
powershell -NoProfile -ExecutionPolicy Bypass -Command "foreach($k in 'HKLM:\SOFTWARE\Policies\Google\Chrome\RestoreOnStartupURLs','HKLM:\SOFTWARE\Policies\Microsoft\Edge\RestoreOnStartupURLs','HKLM:\SOFTWARE\Policies\Mozilla\Firefox\Homepage'){ if(Test-Path $k){ $i=Get-Item $k; if($i.ValueCount -eq 0 -and $i.SubKeyCount -eq 0){ Remove-Item $k; Write-Host ('Chave removida: '+$k) } } }"
echo Politicas removidas.

echo.
echo ===== [2/3] Limpando a URL dos atalhos =====
powershell -NoProfile -ExecutionPolicy Bypass -Command "$u=$env:URL; $sh=New-Object -ComObject WScript.Shell; $dirs=@([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('CommonDesktopDirectory'),[Environment]::GetFolderPath('StartMenu'),[Environment]::GetFolderPath('CommonStartMenu'),(Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar')); foreach($d in $dirs){ if($d -and (Test-Path $d)){ Get-ChildItem $d -Filter *.lnk -Recurse -ErrorAction SilentlyContinue | ForEach-Object { $l=$sh.CreateShortcut($_.FullName); $t=[IO.Path]::GetFileName($l.TargetPath).ToLower(); if(@('chrome.exe','msedge.exe','firefox.exe') -contains $t){ if($l.Arguments.Contains($u)){ $l.Arguments=(($l.Arguments.Replace($u,'')) -replace '\s{2,}',' ').Trim(); $l.Save(); Write-Host ('Atalho limpo: '+$_.FullName) } } } } }"

echo.
echo ===== [3/3] Removendo a tarefa UFN-desautentica-rede =====
schtasks /Query /TN "UFN-desautentica-rede" >nul 2>&1
if errorlevel 1 (
    echo Tarefa nao encontrada, nada a remover.
) else (
    schtasks /Delete /TN "UFN-desautentica-rede" /F
)
if exist "C:\ProgramData\UFN\desautentica-rede.ps1" del /f /q "C:\ProgramData\UFN\desautentica-rede.ps1"
:: Remove a pasta so se estiver vazia
rd "C:\ProgramData\UFN" >nul 2>&1
:: Remove a origem de eventos criada pelo eventcreate
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\EventLog\Application\UFN-rede" /f >nul 2>&1

echo.
echo Remocao concluida. Feche e abra os navegadores para conferir.
pause
exit /b 0