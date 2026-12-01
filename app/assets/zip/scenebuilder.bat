@echo off
rem
rem Launches Scene Builder with the JDK and the JavaFX runtime that are already
rem installed on this machine (Windows).
rem
rem JDK:    JAVA_HOME, else the java command in the PATH.
rem JavaFX: the JDK itself if it bundles JavaFX, else a JavaFX SDK found in
rem         PATH_TO_FX, JAVAFX_HOME or a javafx-sdk-* folder next to this script.
rem
setlocal

set MIN_JAVA=25
set MIN_JAVAFX=25
set JAVAFX_MODULES=javafx.fxml,javafx.media,javafx.swing,javafx.web
set "DIR=%~dp0"

rem --- JDK
set "JAVA="
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "JAVA=%JAVA_HOME%\bin\java.exe"
if not defined JAVA for %%i in (java.exe) do set "JAVA=%%~$PATH:i"
if not defined JAVA goto nojava

set "JAVA_VERSION="
for /f "tokens=3" %%v in ('""%JAVA%" -version 2>&1 | findstr /i /c:" version ""') do set "JAVA_VERSION=%%~v"
set "JAVA_MAJOR="
for /f "delims=.-+" %%m in ("%JAVA_VERSION%") do set "JAVA_MAJOR=%%m"
if not defined JAVA_MAJOR goto nojava
if %JAVA_MAJOR% LSS %MIN_JAVA% goto nojava

rem --- JavaFX
set "JAVAFX_LIB="
set "JAVAFX_VERSION="
for /f "tokens=2 delims=@" %%v in ('""%JAVA%" --list-modules 2>nul | findstr /b /c:"javafx.web@""') do set "JAVAFX_VERSION=%%v"
if defined JAVAFX_VERSION goto checkjavafx

if defined PATH_TO_FX if exist "%PATH_TO_FX%\javafx.web.jar" set "JAVAFX_LIB=%PATH_TO_FX%"
if not defined JAVAFX_LIB if defined JAVAFX_HOME if exist "%JAVAFX_HOME%\lib\javafx.web.jar" set "JAVAFX_LIB=%JAVAFX_HOME%\lib"
if not defined JAVAFX_LIB if defined JAVAFX_HOME if exist "%JAVAFX_HOME%\javafx.web.jar" set "JAVAFX_LIB=%JAVAFX_HOME%"
if not defined JAVAFX_LIB for /d %%d in ("%DIR%javafx-sdk-*") do if exist "%%d\lib\javafx.web.jar" set "JAVAFX_LIB=%%d\lib"
if not defined JAVAFX_LIB goto nojavafx
if exist "%JAVAFX_LIB%\javafx.properties" for /f "tokens=2 delims==" %%v in ('findstr /b /c:"javafx.version=" "%JAVAFX_LIB%\javafx.properties"') do set "JAVAFX_VERSION=%%v"

:checkjavafx
set "JAVAFX_MAJOR="
for /f "delims=.-+" %%m in ("%JAVAFX_VERSION%") do set "JAVAFX_MAJOR=%%m"
if defined JAVAFX_MAJOR if %JAVAFX_MAJOR% LSS %MIN_JAVAFX% echo Warning: Scene Builder requires JavaFX %MIN_JAVAFX% or later, but JavaFX %JAVAFX_VERSION% was found. It may not work as expected. 1>&2

rem --- Run
set "JAR="
for %%j in ("%DIR%app\scenebuilder-*-all.jar") do set "JAR=%%j"
set "MODULE_PATH="
if defined JAVAFX_LIB set MODULE_PATH=--module-path "%JAVAFX_LIB%"

"%JAVA%" %MODULE_PATH% ^
    --add-modules %JAVAFX_MODULES% ^
    --add-opens=javafx.fxml/javafx.fxml=ALL-UNNAMED ^
    --enable-native-access=javafx.graphics,javafx.media,javafx.web,ALL-UNNAMED ^
    --sun-misc-unsafe-memory-access=allow ^
    -Djavafx.allowjs=true ^
    -cp "%JAR%" ^
    com.oracle.javafx.scenebuilder.app.SceneBuilderApp %*
exit /b %ERRORLEVEL%

:nojava
echo Scene Builder requires a JDK %MIN_JAVA% or later, but none was found. 1>&2
echo Install one, or set JAVA_HOME to an existing installation, and try again. 1>&2
exit /b 1

:nojavafx
echo Scene Builder requires JavaFX %MIN_JAVAFX% or later, but it was not found. 1>&2
echo The JDK at %JAVA% doesn't include JavaFX. 1>&2
echo Download the JavaFX SDK for your platform, and either set PATH_TO_FX to its lib folder, 1>&2
echo or unzip it next to this script. Alternatively, use a JDK that bundles JavaFX. 1>&2
exit /b 1
