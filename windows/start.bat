@echo off
chcp 65001 >nul
cd /d "%~dp0"
title LinkProxy 控制台网关服务

echo ======================================================
echo    LinkProxy 高并发 Stratum / EthProxy 代理服务
echo ======================================================
echo.
echo 正在启动 LinkProxy 服务...
echo 首次启动时将自动在控制台打印随机生成的初始账号、密码与访问端口。
echo 如需应急关闭 IP 白名单可追加参数: -close-whitelist
echo.
echo [提示] 生产环境建议右键管理员执行 install-service.bat 注册后台自启服务
echo ======================================================
echo.

if exist "linkproxy-windows-amd64.exe" (
    "linkproxy-windows-amd64.exe"
) else if exist "linkproxy.exe" (
    "linkproxy.exe"
) else if exist "..\linkproxy-windows-amd64.exe" (
    cd /d "%~dp0.."
    "linkproxy-windows-amd64.exe"
) else (
    echo [错误] 未在当前目录或上级目录下找到 linkproxy-windows-amd64.exe!
    echo 请先从 GitHub Releases 下载 Windows 发行包解压至本目录。
    pause
)
