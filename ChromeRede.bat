@echo off
:: Script para computadores que estao no dominio AD
:: Altere para o endeco desejavel
set URL=http://rede.ufn.edu.br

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

echo Politica aplicada. Feche e abra o Chrome para testar.
