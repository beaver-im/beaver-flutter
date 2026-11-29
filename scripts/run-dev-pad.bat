@echo off
chcp 65001 >nul
REM Beaver IM Flutter - run on LDPlayer tablet (PCLM10 / emulator-5572) with DEV environment
setlocal

set "ENV_NAME=dev"
set "DEVICE_ID=emulator-5572"

echo [Beaver] Running on LDPlayer pad %DEVICE_ID% with ENV=%ENV_NAME%
fvm flutter run -d %DEVICE_ID% --dart-define=ENV=%ENV_NAME%

endlocal
