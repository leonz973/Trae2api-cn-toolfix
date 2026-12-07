@echo off
chcp 65001 >nul
rem ============================================================
rem  Trae2api-cn authorization helper (generic copy)
rem  relay:          http://127.0.0.1:8000
rem  local callback: http://127.0.0.1:8765/authorize
rem  generated at:   auto
rem  Generic copy for the default local deployment; use the console download for other deployments.
rem  Keep this header ASCII-only: cmd.exe misparses UTF-8 before chcp takes effect.
rem ============================================================
setlocal enableextensions disabledelayedexpansion
set "RELAY=http://127.0.0.1:8000"
set "PORT=8765"
set "HELPER=%~dp0web_login.py"
set "TMP_HELPER=%HELPER%.download-%RANDOM%"

if exist "%HELPER%\" (
  echo web_login.py 目标不能是文件夹，请更换授权助手目录后重试。
  pause
  exit /b 1
)
echo [1/2] 正在从中转站刷新授权助手脚本 web_login.py ...
del /q "%TMP_HELPER%" >nul 2>nul
curl -fsSL --max-time 20 -o "%TMP_HELPER%" "%RELAY%/web/login/download?as=py"
if errorlevel 1 (
  del /q "%TMP_HELPER%" >nul 2>nul
  echo 授权助手脚本下载失败，请确认本机可以访问 %RELAY%
  pause
  exit /b 1
)
move /y "%TMP_HELPER%" "%HELPER%" >nul
if errorlevel 1 (
  del /q "%TMP_HELPER%" >nul 2>nul
  echo 无法更新授权助手脚本，请检查本目录写入权限。
  pause
  exit /b 1
)

set "PYCMD="
rem 只认能真正执行的 Python：PATH 里的 python 可能只是 WindowsApps 商店占位别名
py -3 -c "import sys;raise SystemExit(sys.version_info[0]!=3)" >nul 2>nul
if not errorlevel 1 set "PYCMD=py -3"
if not defined PYCMD (
  python -c "import sys;raise SystemExit(sys.version_info[0]!=3)" >nul 2>nul
  if not errorlevel 1 set "PYCMD=python"
)
if not defined PYCMD (
  python3 -c "import sys;raise SystemExit(sys.version_info[0]!=3)" >nul 2>nul
  if not errorlevel 1 set "PYCMD=python3"
)
if not defined PYCMD (
  for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*" "%ProgramFiles%\Python3*") do (
    if not defined PYCMD if exist "%%~fD\python.exe" (
      "%%~fD\python.exe" -c "import sys;raise SystemExit(sys.version_info[0]!=3)" >nul 2>nul
      if not errorlevel 1 set "PYCMD="%%~fD\python.exe""
    )
  )
)
if not defined PYCMD (
  echo 未检测到可用的 Python 3（已尝试 py -3 / python / python3 及常见安装目录）。
  echo 若已安装，请重装并勾选 Add to PATH，或在“应用执行别名”里关掉 python.exe。
  pause
  exit /b 1
)

echo [2/2] 启动本机授权监听器: http://127.0.0.1:%PORT%
echo 浏览器会自动打开中转站授权页面，在该页面点击授权登录即可。
%PYCMD% "%HELPER%" --relay "%RELAY%" --port "%PORT%"
if errorlevel 1 (
  echo 启动失败（退出码 %ERRORLEVEL%），请查看上方 Python 报错信息。
  pause
  exit /b 1
)
