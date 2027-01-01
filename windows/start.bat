@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "LP_SUPERVISED=1"
title LinkProxy 控制台网关服务

echo ======================================================
echo    LinkProxy 高并发 Stratum / EthProxy 代理服务
echo ======================================================
echo.
echo 正在启动 LinkProxy 服务...
echo 首次启动时将自动在控制台打印随机生成的初始账号、密码与访问端口。
echo 如需应急关闭 IP 白名单：请在管理员命令行中单次执行 linkproxy-windows-amd64.exe -disable-whitelist（切勿把 -close-whitelist 追加到本脚本）
if exist "install-service.bat" (
    echo.
    echo [提示] 生产环境建议右键管理员执行 install-service.bat 注册后台自启服务
)
echo ======================================================
echo.

rem Supervisor loop. Exit code contract with linkproxy:
rem   0  = normal stop        -> leave the loop
rem   3  = Web console stop   -> leave the loop
rem   42 = restart / upgrade  -> start one new instance after 1s
rem   other                   -> crash, restart after 3s
:lp_supervise_loop
cd /d "%~dp0"
if exist "linkproxy-windows-amd64.exe" (
    "linkproxy-windows-amd64.exe" %*
) else if exist "linkproxy.exe" (
    "linkproxy.exe" %*
) else if exist "..\linkproxy-windows-amd64.exe" (
    cd /d "%~dp0.."
    "linkproxy-windows-amd64.exe" %*
) else (
    echo [错误] 未在当前目录或上级目录下找到 linkproxy-windows-amd64.exe!
    echo 请先从官方发布渠道下载 Windows 发行包解压至本目录。
    if not "%LP_SERVICE%"=="1" pause
    exit /b 1
)
set "LP_EXIT_CODE=%ERRORLEVEL%"

if "%LP_EXIT_CODE%"=="0" exit /b 0
if "%LP_EXIT_CODE%"=="3" exit /b 0
if "%LP_EXIT_CODE%"=="42" goto :lp_restart_requested

echo [守护] LinkProxy 异常退出 (退出码 %LP_EXIT_CODE%)，3 秒后自动重启...
timeout /t 3 /nobreak >nul 2>&1 || ping -n 4 127.0.0.1 >nul
goto :lp_supervise_loop

:lp_restart_requested
echo [守护] 收到重启 / 热升级请求 (退出码 42)，1 秒后重新拉起 LinkProxy...
timeout /t 1 /nobreak >nul 2>&1 || ping -n 2 127.0.0.1 >nul
goto :lp_supervise_loop
