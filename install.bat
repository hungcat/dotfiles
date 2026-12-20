@echo off
rem Install dotfiles on Windows by linking entries into %USERPROFILE%.
rem - Directories such as .vim, .tools, and .config\nvim use junctions.
rem - Files use symbolic links, falling back to hard links if needed.
rem - Also links %LOCALAPPDATA%\nvim to .config\nvim for Neovim/Neovide.
rem - Existing entries are replaced only after confirmation.
setlocal
echo %~nx0: Running.

set "DOTFILES_DIR=%~dp0"
set "TARGET_HOME=%USERPROFILE%"

if not defined TARGET_HOME (
  echo %~nx0: Error. USERPROFILE is not set. 1>&2
  exit /b 1
)

pushd "%DOTFILES_DIR%" || exit /b 1

set "FAILED="

for /f "delims=" %%f in ('dir /b /a ".?*"') do (
  call :link_entry "%%f"
  if errorlevel 1 set "FAILED=1"
)

if exist "%DOTFILES_DIR%.config\" (
  if not exist "%TARGET_HOME%\.config\" (
    if exist "%TARGET_HOME%\.config" (
      echo %~nx0: Error. "%TARGET_HOME%\.config" exists and is not a directory. 1>&2
      set "FAILED=1"
      goto :config_done
    )
    mkdir "%TARGET_HOME%\.config"
    if errorlevel 1 (
      echo %~nx0: Error. Failed to create "%TARGET_HOME%\.config". 1>&2
      set "FAILED=1"
      goto :config_done
    )
  )
  for /f "delims=" %%f in ('dir /b /a "%DOTFILES_DIR%.config" 2^>nul') do (
    call :link_config_entry "%%f"
    if errorlevel 1 set "FAILED=1"
  )
)

if defined LOCALAPPDATA (
  if exist "%DOTFILES_DIR%.config\nvim\" (
    call :link "%DOTFILES_DIR%.config\nvim" "%LOCALAPPDATA%\nvim"
    if errorlevel 1 set "FAILED=1"
  )
)

:config_done
popd

if defined FAILED (
  echo %~nx0: Some entries failed.
  exit /b 1
)

echo %~nx0: Complete!
exit /b 0

:link_entry
set "name=%~1"
if "%name%"==".git" exit /b 0
if "%name%"==".gitignore" exit /b 0
if "%name%"==".gitmodules" exit /b 0
if "%name%"==".gitattributes" exit /b 0
if "%name%"==".config" exit /b 0
call :link "%DOTFILES_DIR%%name%" "%TARGET_HOME%\%name%"
exit /b %errorlevel%

:link_config_entry
set "name=%~1"
call :link "%DOTFILES_DIR%.config\%name%" "%TARGET_HOME%\.config\%name%"
exit /b %errorlevel%

:link
set "src=%~1"
set "dst=%~2"

if exist "%dst%\" goto :replace
if exist "%dst%" goto :replace
goto :create

:replace
set "answer="
set /p "answer=Replace %dst% with a link to %src%? [y/N]: "
if /i not "%answer%"=="y" (
  echo Skipped: %dst%
  exit /b 0
)
if exist "%dst%\" (
  fsutil reparsepoint query "%dst%" >nul 2>&1
  if not errorlevel 1 (
    rmdir "%dst%" || exit /b 1
  ) else (
    rmdir /s /q "%dst%" || exit /b 1
  )
) else (
  del /f /q "%dst%" || exit /b 1
)

:create
if exist "%src%\" (
  mklink /J "%dst%" "%src%" >nul 2>&1
  if errorlevel 1 goto :link_failed
  echo Linked directory: %dst% -^> %src%
  exit /b 0
)

mklink "%dst%" "%src%" >nul 2>&1
if not errorlevel 1 (
  echo Linked: %dst% -^> %src%
  exit /b 0
)

mklink /H "%dst%" "%src%" >nul 2>&1
if errorlevel 1 goto :link_failed
echo Linked ^(hardlink^): %dst% -^> %src%
exit /b 0

:link_failed
echo %~nx0: Failed to link "%dst%" -^> "%src%" 1>&2
exit /b 1
