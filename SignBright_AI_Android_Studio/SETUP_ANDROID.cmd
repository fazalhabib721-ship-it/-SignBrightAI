@echo off
setlocal
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter SDK was not found on PATH. Open a terminal where flutter --version works.
  exit /b 1
)
where py >nul 2>nul
if errorlevel 1 (
  echo Python Launcher was not found. Install Python with the Windows launcher.
  exit /b 1
)

if not exist "android\app\build.gradle.kts" (
  echo Generating Android platform files...
  call flutter create --empty --platforms=android --org com.example .
  if errorlevel 1 exit /b 1
)

echo Applying CameraX and MediaPipe configuration...
py -3 install_android.py . %*
if errorlevel 1 exit /b 1

call flutter pub get
if errorlevel 1 exit /b 1

echo.
echo Setup complete. Open this folder in Android Studio.
echo Select your Android phone and press Run on lib/main.dart.
