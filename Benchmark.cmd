@echo off
setlocal
if not exist "%~dp0Freedom City.exe" (
  echo Extract the complete Windows game ZIP before running this test.
  exit /b 1
)
echo Freedom City - 720p Potato benchmark. Leave the controls untouched.
echo The report will be saved locally in %%APPDATA%%\FreedomCity-04\benchmarks
start "" /wait "%~dp0Freedom City.exe" --resolution 1280x720 --disable-vsync -- --qa --tour --potato
exit /b %errorlevel%
