@echo off
setlocal EnableExtensions
chcp 65001 >nul
pushd "%~dp0"

echo.
echo   雪夜粒子圣诞树 · 本地启动
echo   ----------------------------------------
echo.

if not exist "index.html" (
  echo   [错误] 这里没有找到 index.html。
  echo   请把 start.bat 和 index.html 放在同一个文件夹里再双击。
  echo.
  pause
  exit /b 1
)

rem ---------- 1. 找 Python 3 ----------
set "PY="
python -c "import sys;sys.exit(0 if sys.version_info[0]==3 else 1)" >nul 2>nul
if not errorlevel 1 set "PY=python"
if not defined PY (
  py -3 -c "import sys;sys.exit(0 if sys.version_info[0]==3 else 1)" >nul 2>nul
  if not errorlevel 1 set "PY=py -3"
)
if not defined PY (
  python3 -c "import sys;sys.exit(0 if sys.version_info[0]==3 else 1)" >nul 2>nul
  if not errorlevel 1 set "PY=python3"
)
if defined PY (
  echo   已找到 Python：%PY%
) else (
  echo   没有检测到 Python，将用 Windows 自带的 PowerShell 启动服务（无需安装任何东西）
  if not exist "serve.ps1" (
    echo   [错误] 找不到 serve.ps1，请确认它和 start.bat 在同一个文件夹里。
    pause
    popd
    exit /b 1
  )
)

rem ---------- 2. 找 Edge ----------
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%LocalAppData%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE="
rem 专用 Edge 配置目录：独立进程运行，autoplay 参数必定生效（不受已开的 Edge 窗口影响）
set "EDGE_PROFILE=%LocalAppData%\NoelTree\Edge"

rem ---------- 3. 选端口：优先 8123，被占用就往后找 ----------
set "REUSE="
set "PORT=8123"
call :pick_port
if errorlevel 1 goto :no_port

if defined REUSE (
  echo   检测到服务已在运行，直接打开页面。
  goto :open_browser
)

echo   服务地址：http://localhost:%PORT%/
echo   关闭本窗口即停止服务。
echo.

rem 后台等端口就绪（最多 15 秒）再开浏览器，避免抢跑
start "" powershell -NoProfile -WindowStyle Hidden -Command "for($i=0;$i -lt 60;$i++){ try { $null = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:%PORT%/' -TimeoutSec 1 -ErrorAction Stop; break } catch { Start-Sleep -Milliseconds 250 } }; if ('%EDGE%' -ne '' -and (Test-Path '%EDGE%')) { Start-Process -FilePath '%EDGE%' -ArgumentList @('--autoplay-policy=no-user-gesture-required','--user-data-dir=%EDGE_PROFILE%','--no-first-run','--no-default-browser-check','http://localhost:%PORT%/?v=37') } else { Start-Process 'http://localhost:%PORT%/?v=37' }"

if defined PY (
  %PY% -m http.server %PORT% --bind 127.0.0.1
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "serve.ps1" -Port %PORT%
)
echo.
echo   服务已停止。
pause
popd
exit /b 0

rem ---------- 复用已有服务，直接开浏览器 ----------
:open_browser
if defined EDGE (
  start "" "%EDGE%" --autoplay-policy=no-user-gesture-required --user-data-dir="%EDGE_PROFILE%" --no-first-run --no-default-browser-check "http://localhost:%PORT%/?v=37"
) else (
  start "" "http://localhost:%PORT%/?v=37"
)
popd
exit /b 0

rem ---------- 子程序：找空闲端口 ----------
:pick_port
set "PORT=8123"
:pp_loop
powershell -NoProfile -Command "try { $c = New-Object Net.Sockets.TcpClient; $c.Connect('127.0.0.1', %PORT%); $c.Close(); exit 0 } catch { exit 1 }" >nul 2>nul
if errorlevel 1 exit /b 0
if "%PORT%"=="8123" (
  powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8123/' -TimeoutSec 2; if ($r.Content -match '__noel') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>nul
  if not errorlevel 1 (
    set "REUSE=1"
    exit /b 0
  )
)
set /a PORT+=1
if %PORT% gtr 8135 exit /b 1
goto :pp_loop

rem ---------- 出错提示 ----------
:no_port
echo.
echo   [错误] 8123-8135 端口都被占用了。
echo   请关掉占用这些端口的程序（或上一份没关的启动窗口）后再试。
echo.
pause
popd
exit /b 1
