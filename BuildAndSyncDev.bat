@echo off
setlocal EnableExtensions

set "REPO=%~dp0"
cd /d "%REPO%"

powershell -NoProfile -Command "if (Get-Process -Name 'Alife.Client.Windows' -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
if not errorlevel 1 (
  echo [ERROR] Alife.Client.Windows is still running.
  echo         Close it completely before building so old DLLs are not kept in use.
  exit /b 2
)

echo ============================================
echo  1/2 Build function plugins
echo      Debug loads Sources\Alife.Function and hot-compiles it.
echo      Razor plugins need this step so their UI g.cs files exist.
echo ============================================
for /r "%REPO%Sources\Alife.Function" %%P in (*.csproj) do (
  echo.
  echo Building %%~nxP
  dotnet build "%%P" -c Debug --nologo
  if errorlevel 1 exit /b 1
)

echo.
echo ============================================
echo  2/2 Build the Windows Debug client
echo ============================================
dotnet build "%REPO%sources\Alife.Client\Alife.Client.Windows\Alife.Client.Windows.csproj" -c Debug --nologo
if errorlevel 1 exit /b 1

set "OUT=%REPO%Outputs\Alife.Client.Windows\Debug\net10.0-windows10.0.19041.0\win-x64\Alife.Client.Windows.exe"

echo.
echo ============================================
echo  Build completed.
echo  Output: %OUT%
echo ============================================

if /I "%~1"=="/run" (
  echo Starting Alife.Client.Windows...
  start "" "%OUT%"
) else (
  echo Start that exe, or run: BuildAndSyncDev.bat /run
)

exit /b 0
