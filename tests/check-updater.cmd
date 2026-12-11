@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "work=%TEMP%\DroverProbe-%RANDOM%-%RANDOM%"
mkdir "%work%" || exit /b 1
set "result=1"
rem Load a copy by absolute path under a neutral name, after the test host starts.
copy /b "%~dp0..\Win64\Release\version.dll" "%work%\drover.dll" >nul || goto cleanup
"%BDS%\bin\dcc64.exe" -Q -B -E"%work%" "%~dp0UpdaterProbe.dpr" || goto cleanup
set "ALL_PROXY="
call :check Discord socks5://127.0.0.1:10808 socks5://127.0.0.1:10808 || goto cleanup
set "ALL_PROXY=http://localhost:8080"
call :check DiscordCanary SOCKS5://localhost:1080 socks5://localhost:1080 || goto cleanup
call :check DiscordPTB socks5://[::1]:1080 socks5://[::1]:1080 || goto cleanup
call :check Discord "" %ALL_PROXY% || goto cleanup
call :check Discord http://localhost:3128 %ALL_PROXY% || goto cleanup
call :check Discord socks5://user:pass@localhost:1080 %ALL_PROXY% || goto cleanup
call :check Discord socks5://localhost:65536 %ALL_PROXY% || goto cleanup
call :check Other socks5://127.0.0.1:1080 %ALL_PROXY% || goto cleanup
echo Updater proxy tests passed.
set "result=0"

:cleanup
rmdir /s /q "%work%"
exit /b %result%

:check
echo Checking %~1 with proxy=%~2
copy /b /y "%work%\UpdaterProbe.exe" "%work%\%~1.exe" >nul || exit /b 1
> "%work%\drover.ini" echo [drover]
>> "%work%\drover.ini" echo proxy=%~2
"%work%\%~1.exe" "%~3"
exit /b %errorlevel%
