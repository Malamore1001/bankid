@echo off
echo Bygger QR Scanner Overlay som .exe...
echo.

REM Kontrollera om PyInstaller är installerat
python -c "import PyInstaller" 2>nul
if errorlevel 1 (
    echo Installerar PyInstaller...
    pip install pyinstaller
)

echo.
echo Bygger .exe-fil...
pyinstaller --onefile --windowed --name "QR Scanner Overlay" --icon=NONE overlay_scanner.py

echo.
echo Klart! .exe-filen finns i dist-mappen.
pause
