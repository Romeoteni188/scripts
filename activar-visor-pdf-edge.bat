@echo off
title Activar visor PDF en Microsoft Edge

echo Cerrando Microsoft Edge...
taskkill /F /IM msedge.exe >nul 2>&1

echo Configurando Edge para visualizar PDF en el navegador...

REM Desactiva la politica que obliga a abrir/descargar PDFs externamente
reg add "HKCU\Software\Policies\Microsoft\Edge" /v AlwaysOpenPdfExternally /t REG_DWORD /d 0 /f

REM Tambien lo aplica a nivel de maquina si ejecutas como administrador
reg add "HKLM\Software\Policies\Microsoft\Edge" /v AlwaysOpenPdfExternally /t REG_DWORD /d 0 /f >nul 2>&1

echo.
echo Listo. Ahora Edge deberia abrir los PDF en el navegador.
echo.
echo Verifica tambien en Edge:
echo edge://settings/content/pdfDocuments
echo.
echo La opcion "Descargar siempre archivos PDF" debe estar DESACTIVADA.
echo.
pause
