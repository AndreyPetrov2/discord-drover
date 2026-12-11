@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not exist "%BDS%\bin\CodeGear.Delphi.Targets" (
    echo Run this command in the RAD Studio Command Prompt with Delphi Win64 installed.
    exit /b 1
)
pushd "%~dp0" || exit /b 1
msbuild drover.dproj /nologo /t:Build /p:Config=Release /p:Platform=Win64 || goto failed
copy /y /b "Win64\Release\drover.dll" "Win64\Release\version.dll" >nul || goto failed
echo Built "%CD%\Win64\Release\version.dll"
if /i "%~1"=="test" (
    call tests\check-updater.cmd || goto failed
)
popd
exit /b 0

:failed
popd
exit /b 1
