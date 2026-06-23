@echo off
title Activar modo oscuro para Excel / Office + Macro de celdas oscuras

echo Cerrando Excel y aplicaciones de Office...
taskkill /F /IM excel.exe >nul 2>&1
taskkill /F /IM winword.exe >nul 2>&1
taskkill /F /IM powerpnt.exe >nul 2>&1
taskkill /F /IM outlook.exe >nul 2>&1

echo.
echo Activando modo oscuro de Windows...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v AppsUseLightTheme /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v SystemUsesLightTheme /t REG_DWORD /d 0 /f

echo.
echo Activando tema negro de Office / Excel...
reg add "HKCU\Software\Microsoft\Office\16.0\Common" /v "UI Theme" /t REG_DWORD /d 4 /f

echo.
echo Permitiendo que el script agregue macros a Excel...
reg add "HKCU\Software\Microsoft\Office\16.0\Excel\Security" /v AccessVBOM /t REG_DWORD /d 1 /f
reg add "HKCU\Software\Microsoft\Office\16.0\Excel\Security" /v VBAWarnings /t REG_DWORD /d 1 /f

echo.
echo Creando archivos temporales...

set "TEMPVBS=%TEMP%\crear_macro_modo_oscuro_excel.vbs"
set "TEMPBAS=%TEMP%\ModuloModoOscuroExcel.bas"

if exist "%TEMPVBS%" del "%TEMPVBS%" >nul 2>&1
if exist "%TEMPBAS%" del "%TEMPBAS%" >nul 2>&1

echo.
echo Creando modulo VBA...

>> "%TEMPBAS%" echo Attribute VB_Name = "ModoOscuroExcel"
>> "%TEMPBAS%" echo Option Explicit
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Private Const COLOR_OSCURO As Long = 2105376
>> "%TEMPBAS%" echo Private Const COLOR_TEXTO_OSCURO As Long = 15132390
>> "%TEMPBAS%" echo Private Const COLOR_BORDE As Long = 5263440
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Private Sub AplicarOscuroAHoja(ByVal ws As Worksheet)
>> "%TEMPBAS%" echo     Dim rngData As Range
>> "%TEMPBAS%" echo     Dim c As Range
>> "%TEMPBAS%" echo     Dim dictFill As Object
>> "%TEMPBAS%" echo     Dim dictFont As Object
>> "%TEMPBAS%" echo     Dim dictPattern As Object
>> "%TEMPBAS%" echo     Dim addr As Variant
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     Set dictFill = CreateObject("Scripting.Dictionary")
>> "%TEMPBAS%" echo     Set dictFont = CreateObject("Scripting.Dictionary")
>> "%TEMPBAS%" echo     Set dictPattern = CreateObject("Scripting.Dictionary")
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     Set rngData = ws.UsedRange
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     For Each c In rngData.Cells
>> "%TEMPBAS%" echo         If c.Interior.Pattern ^<^> xlNone Then
>> "%TEMPBAS%" echo             If c.Interior.Color ^<^> COLOR_OSCURO Then
>> "%TEMPBAS%" echo                 dictFill(c.Address) = c.Interior.Color
>> "%TEMPBAS%" echo                 dictFont(c.Address) = c.Font.Color
>> "%TEMPBAS%" echo                 dictPattern(c.Address) = c.Interior.Pattern
>> "%TEMPBAS%" echo             End If
>> "%TEMPBAS%" echo         End If
>> "%TEMPBAS%" echo     Next c
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     ws.Cells.Interior.Color = COLOR_OSCURO
>> "%TEMPBAS%" echo     ws.Cells.Font.Color = COLOR_TEXTO_OSCURO
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     For Each addr In dictFill.Keys
>> "%TEMPBAS%" echo         With ws.Range(CStr(addr))
>> "%TEMPBAS%" echo             .Interior.Pattern = dictPattern(addr)
>> "%TEMPBAS%" echo             .Interior.Color = dictFill(addr)
>> "%TEMPBAS%" echo             .Font.Color = dictFont(addr)
>> "%TEMPBAS%" echo         End With
>> "%TEMPBAS%" echo     Next addr
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo End Sub
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Private Sub AplicarClaroAHoja(ByVal ws As Worksheet)
>> "%TEMPBAS%" echo     Dim rngData As Range
>> "%TEMPBAS%" echo     Dim c As Range
>> "%TEMPBAS%" echo     Dim dictFill As Object
>> "%TEMPBAS%" echo     Dim dictFont As Object
>> "%TEMPBAS%" echo     Dim dictPattern As Object
>> "%TEMPBAS%" echo     Dim addr As Variant
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     Set dictFill = CreateObject("Scripting.Dictionary")
>> "%TEMPBAS%" echo     Set dictFont = CreateObject("Scripting.Dictionary")
>> "%TEMPBAS%" echo     Set dictPattern = CreateObject("Scripting.Dictionary")
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     Set rngData = ws.UsedRange
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     For Each c In rngData.Cells
>> "%TEMPBAS%" echo         If c.Interior.Pattern ^<^> xlNone Then
>> "%TEMPBAS%" echo             If c.Interior.Color ^<^> COLOR_OSCURO Then
>> "%TEMPBAS%" echo                 dictFill(c.Address) = c.Interior.Color
>> "%TEMPBAS%" echo                 dictFont(c.Address) = c.Font.Color
>> "%TEMPBAS%" echo                 dictPattern(c.Address) = c.Interior.Pattern
>> "%TEMPBAS%" echo             End If
>> "%TEMPBAS%" echo         End If
>> "%TEMPBAS%" echo     Next c
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     ws.Cells.Interior.ColorIndex = xlNone
>> "%TEMPBAS%" echo     ws.Cells.Font.Color = RGB(0, 0, 0)
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     For Each addr In dictFill.Keys
>> "%TEMPBAS%" echo         With ws.Range(CStr(addr))
>> "%TEMPBAS%" echo             .Interior.Pattern = dictPattern(addr)
>> "%TEMPBAS%" echo             .Interior.Color = dictFill(addr)
>> "%TEMPBAS%" echo             .Font.Color = dictFont(addr)
>> "%TEMPBAS%" echo         End With
>> "%TEMPBAS%" echo     Next addr
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo End Sub
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Sub ModoOscuroHoja()
>> "%TEMPBAS%" echo     AplicarOscuroAHoja ActiveSheet
>> "%TEMPBAS%" echo     MsgBox "Modo oscuro aplicado a la hoja actual sin borrar colores existentes.", vbInformation
>> "%TEMPBAS%" echo End Sub
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Sub ModoOscuroTodasLasHojas()
>> "%TEMPBAS%" echo     Dim ws As Worksheet
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     For Each ws In ThisWorkbook.Worksheets
>> "%TEMPBAS%" echo         AplicarOscuroAHoja ws
>> "%TEMPBAS%" echo     Next ws
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     MsgBox "Modo oscuro aplicado a todas las hojas sin borrar colores existentes.", vbInformation
>> "%TEMPBAS%" echo End Sub
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Sub ModoClaroHoja()
>> "%TEMPBAS%" echo     AplicarClaroAHoja ActiveSheet
>> "%TEMPBAS%" echo     MsgBox "Modo claro aplicado a la hoja actual conservando colores existentes.", vbInformation
>> "%TEMPBAS%" echo End Sub
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo Sub ModoClaroTodasLasHojas()
>> "%TEMPBAS%" echo     Dim ws As Worksheet
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     For Each ws In ThisWorkbook.Worksheets
>> "%TEMPBAS%" echo         AplicarClaroAHoja ws
>> "%TEMPBAS%" echo     Next ws
>> "%TEMPBAS%" echo.
>> "%TEMPBAS%" echo     MsgBox "Modo claro aplicado a todas las hojas conservando colores existentes.", vbInformation
>> "%TEMPBAS%" echo End Sub

echo.
echo Creando script VBS para generar el Excel con macros...

>> "%TEMPVBS%" echo On Error Resume Next
>> "%TEMPVBS%" echo Err.Clear
>> "%TEMPVBS%" echo Set xl = CreateObject("Excel.Application")
>> "%TEMPVBS%" echo If Err.Number ^<^> 0 Then
>> "%TEMPVBS%" echo     MsgBox "No se pudo abrir Excel. Error: " ^& Err.Description, 16, "Error"
>> "%TEMPVBS%" echo     WScript.Quit
>> "%TEMPVBS%" echo End If
>> "%TEMPVBS%" echo.
>> "%TEMPVBS%" echo xl.Visible = False
>> "%TEMPVBS%" echo xl.DisplayAlerts = False
>> "%TEMPVBS%" echo.
>> "%TEMPVBS%" echo Set wb = xl.Workbooks.Add
>> "%TEMPVBS%" echo Err.Clear
>> "%TEMPVBS%" echo wb.VBProject.VBComponents.Import "%TEMPBAS%"
>> "%TEMPVBS%" echo If Err.Number ^<^> 0 Then
>> "%TEMPVBS%" echo     MsgBox "No se pudo agregar la macro. Activa en Excel: Archivo > Opciones > Centro de confianza > Configuracion de macros > Confiar en el acceso al modelo de objetos de proyectos de VBA.", 16, "Error VBA"
>> "%TEMPVBS%" echo     wb.Close False
>> "%TEMPVBS%" echo     xl.Quit
>> "%TEMPVBS%" echo     WScript.Quit
>> "%TEMPVBS%" echo End If
>> "%TEMPVBS%" echo.
>> "%TEMPVBS%" echo desktop = CreateObject("WScript.Shell").SpecialFolders("Desktop")
>> "%TEMPVBS%" echo archivo = desktop ^& "\MacrosModoOscuroExcel.xlsm"
>> "%TEMPVBS%" echo.
>> "%TEMPVBS%" echo If CreateObject("Scripting.FileSystemObject").FileExists(archivo) Then
>> "%TEMPVBS%" echo     CreateObject("Scripting.FileSystemObject").DeleteFile archivo, True
>> "%TEMPVBS%" echo End If
>> "%TEMPVBS%" echo.
>> "%TEMPVBS%" echo wb.SaveAs archivo, 52
>> "%TEMPVBS%" echo wb.Close False
>> "%TEMPVBS%" echo xl.Quit
>> "%TEMPVBS%" echo Set xl = Nothing
>> "%TEMPVBS%" echo.
>> "%TEMPVBS%" echo MsgBox "Listo. Se creo el archivo: " ^& archivo, 64, "Modo oscuro Excel"

echo.
echo Creando archivo Excel con macros en el Escritorio...
cscript //nologo "%TEMPVBS%"

del "%TEMPVBS%" >nul 2>&1
del "%TEMPBAS%" >nul 2>&1

echo.
echo LISTO
echo.
echo Se activo:
echo - Modo oscuro de Windows
echo - Tema negro de Office / Excel
echo - Permiso para macros VBA
echo.
echo Tambien se creo este archivo en tu Escritorio:
echo MacrosModoOscuroExcel.xlsm
echo.
echo Abre ese archivo y usa:
echo ALT + F8
echo.
echo Macros disponibles:
echo - ModoOscuroHoja
echo - ModoOscuroTodasLasHojas
echo - ModoClaroHoja
echo - ModoClaroTodasLasHojas
echo.
echo IMPORTANTE:
echo Esto no agrega el boton automaticamente a la cinta.
echo Puedes agregarlo manualmente en:
echo Archivo ^> Opciones ^> Barra de herramientas de acceso rapido ^> Macros
echo.
pause
