@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title LinkProxy 后台服务卸载

net session >nul 2>&1
if errorlevel 1 goto :lp_need_admin

set "TASK_NAME=LinkProxy"

echo [提示] 建议先在 Web 控制台点击"关闭服务"，让 LinkProxy 优雅停止监听并落盘数据后再卸载。
echo.

schtasks /end /tn "%TASK_NAME%" >nul 2>&1
schtasks /delete /tn "%TASK_NAME%" /f
if errorlevel 1 goto :lp_delete_fail

echo [成功] 已删除计划任务 "%TASK_NAME%"。data 目录与程序文件均已保留，未做删除。
endlocal
exit /b 0

:lp_need_admin
echo [错误] 需要管理员权限：请右键 uninstall-service.bat 选择"以管理员身份运行"。
endlocal
exit /b 1

:lp_delete_fail
echo [错误] 删除计划任务 "%TASK_NAME%" 失败 (可能尚未注册)。
endlocal
exit /b 1
