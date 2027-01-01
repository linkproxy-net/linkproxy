@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title LinkProxy 后台服务安装

rem Registers LinkProxy as a SYSTEM boot task running start.bat (supervisor loop) from a
rem locked-down %ProgramFiles%\LinkProxy directory. Must be run as Administrator.

net session >nul 2>&1
if errorlevel 1 goto :lp_need_admin

set "INSTALL_DIR=%ProgramFiles%\LinkProxy"
set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"
set "TASK_NAME=LinkProxy"

set "LP_EXE="
if exist "%SRC_DIR%\linkproxy-windows-amd64.exe" set "LP_EXE=linkproxy-windows-amd64.exe"
if not defined LP_EXE if exist "%SRC_DIR%\linkproxy.exe" set "LP_EXE=linkproxy.exe"
if not defined LP_EXE goto :lp_no_exe
if not exist "%SRC_DIR%\start.bat" goto :lp_no_exe

rem Detect a running foreground instance (never copy a live SQLite WAL, never start a second instance).
set "LP_RUNNING=0"
tasklist /FI "IMAGENAME eq linkproxy-windows-amd64.exe" 2>nul | find /I "linkproxy-windows-amd64.exe" >nul && set "LP_RUNNING=1"
tasklist /FI "IMAGENAME eq linkproxy.exe" 2>nul | find /I "linkproxy.exe" >nul && set "LP_RUNNING=1"

if /I "%SRC_DIR%"=="%INSTALL_DIR%" goto :lp_acl

echo 正在部署 LinkProxy 至 "%INSTALL_DIR%" ...
if not exist "%INSTALL_DIR%\" mkdir "%INSTALL_DIR%"
if not exist "%INSTALL_DIR%\" goto :lp_copy_fail

if not exist "%SRC_DIR%\data\" goto :lp_copy_files
if "%LP_RUNNING%"=="1" goto :lp_running_with_data
xcopy "%SRC_DIR%\data" "%INSTALL_DIR%\data\" /E /I /H /K /Y /Q >nul
if errorlevel 1 goto :lp_copy_fail

:lp_copy_files
copy /Y "%SRC_DIR%\%LP_EXE%" "%INSTALL_DIR%\%LP_EXE%" >nul
if errorlevel 1 goto :lp_copy_fail
copy /Y "%SRC_DIR%\start.bat" "%INSTALL_DIR%\start.bat" >nul
if errorlevel 1 goto :lp_copy_fail
if exist "%SRC_DIR%\install-service.bat" copy /Y "%SRC_DIR%\install-service.bat" "%INSTALL_DIR%\install-service.bat" >nul
if exist "%SRC_DIR%\uninstall-service.bat" copy /Y "%SRC_DIR%\uninstall-service.bat" "%INSTALL_DIR%\uninstall-service.bat" >nul
if exist "%SRC_DIR%\README.md" copy /Y "%SRC_DIR%\README.md" "%INSTALL_DIR%\README.md" >nul

:lp_acl
rem Fail-closed ownership + ACL: Administrators own the tree; only SYSTEM and Administrators have access.
echo 正在加固安装目录所有权与访问控制 ...
icacls "%INSTALL_DIR%" /setowner "*S-1-5-32-544" /T /C >nul
if errorlevel 1 goto :lp_acl_fail
icacls "%INSTALL_DIR%" /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" /T /C >nul
if errorlevel 1 goto :lp_acl_fail

rem Register the boot task from XML: no 72h execution limit, no battery conditions, single instance.
set "TASK_XML=%TEMP%\linkproxy_task_%RANDOM%%RANDOM%.xml"
if exist "%TASK_XML%" del /f /q "%TASK_XML%" >nul 2>&1
>"%TASK_XML%" echo ^<?xml version="1.0" encoding="UTF-8"?^>
>>"%TASK_XML%" echo ^<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task"^>
>>"%TASK_XML%" echo   ^<RegistrationInfo^>^<Description^>LinkProxy supervised service (start.bat)^</Description^>^</RegistrationInfo^>
>>"%TASK_XML%" echo   ^<Triggers^>^<BootTrigger^>^<Enabled^>true^</Enabled^>^</BootTrigger^>^</Triggers^>
>>"%TASK_XML%" echo   ^<Principals^>^<Principal id="Author"^>^<UserId^>S-1-5-18^</UserId^>^<RunLevel^>HighestAvailable^</RunLevel^>^</Principal^>^</Principals^>
>>"%TASK_XML%" echo   ^<Settings^>
>>"%TASK_XML%" echo     ^<MultipleInstancesPolicy^>IgnoreNew^</MultipleInstancesPolicy^>
>>"%TASK_XML%" echo     ^<DisallowStartIfOnBatteries^>false^</DisallowStartIfOnBatteries^>
>>"%TASK_XML%" echo     ^<StopIfGoingOnBatteries^>false^</StopIfGoingOnBatteries^>
>>"%TASK_XML%" echo     ^<AllowHardTerminate^>true^</AllowHardTerminate^>
>>"%TASK_XML%" echo     ^<StartWhenAvailable^>true^</StartWhenAvailable^>
>>"%TASK_XML%" echo     ^<AllowStartOnDemand^>true^</AllowStartOnDemand^>
>>"%TASK_XML%" echo     ^<Enabled^>true^</Enabled^>
>>"%TASK_XML%" echo     ^<ExecutionTimeLimit^>PT0S^</ExecutionTimeLimit^>
>>"%TASK_XML%" echo     ^<RestartOnFailure^>^<Interval^>PT1M^</Interval^>^<Count^>3^</Count^>^</RestartOnFailure^>
>>"%TASK_XML%" echo   ^</Settings^>
>>"%TASK_XML%" echo   ^<Actions Context="Author"^>
>>"%TASK_XML%" echo     ^<Exec^>
>>"%TASK_XML%" echo       ^<Command^>cmd.exe^</Command^>
>>"%TASK_XML%" echo       ^<Arguments^>/c "set LP_SERVICE=1&amp;&amp; call "%INSTALL_DIR%\start.bat""^</Arguments^>
>>"%TASK_XML%" echo       ^<WorkingDirectory^>%INSTALL_DIR%^</WorkingDirectory^>
>>"%TASK_XML%" echo     ^</Exec^>
>>"%TASK_XML%" echo   ^</Actions^>
>>"%TASK_XML%" echo ^</Task^>

schtasks /create /tn "%TASK_NAME%" /xml "%TASK_XML%" /f
set "LP_TASK_RC=%ERRORLEVEL%"
del /f /q "%TASK_XML%" >nul 2>&1
if not "%LP_TASK_RC%"=="0" goto :lp_task_fail

echo.
echo [成功] 已注册开机自启计划任务 "%TASK_NAME%" (SYSTEM)，安装目录: "%INSTALL_DIR%"
if "%LP_RUNNING%"=="1" goto :lp_running_hint
schtasks /run /tn "%TASK_NAME%" >nul
if errorlevel 1 echo [警告] 计划任务已注册但立即启动失败，可重启主机或手动执行: schtasks /run /tn "%TASK_NAME%"
if not errorlevel 1 echo [成功] LinkProxy 后台服务已启动。
goto :lp_done

:lp_running_hint
echo [提示] 检测到前台 LinkProxy 实例正在运行，为避免双实例抢占端口未自动启动后台服务。
echo        请先关闭前台实例 (Web 控制台点击"关闭服务" 或关闭 start.bat 窗口)，
echo        然后执行: schtasks /run /tn "%TASK_NAME%"  或重启主机。
goto :lp_done

:lp_need_admin
echo [错误] 需要管理员权限：请右键 install-service.bat 选择"以管理员身份运行"。
goto :lp_fail

:lp_no_exe
echo [错误] 当前目录缺少 linkproxy-windows-amd64.exe (或 linkproxy.exe) / start.bat，请在完整解压的发行包目录中运行。
goto :lp_fail

:lp_running_with_data
echo [错误] 检测到 LinkProxy 正在运行，无法安全迁移 data 目录 (SQLite WAL 正在写入)。
echo        请先关闭前台实例后重新运行 install-service.bat。
goto :lp_fail

:lp_copy_fail
echo [错误] 部署文件至 "%INSTALL_DIR%" 失败，已中止安装。
goto :lp_fail

:lp_acl_fail
echo [错误] 加固 "%INSTALL_DIR%" 所有权 / ACL 失败，已中止安装 (未注册计划任务)。
goto :lp_fail

:lp_task_fail
echo [错误] 注册计划任务 "%TASK_NAME%" 失败 (schtasks 退出码 %LP_TASK_RC%)。
goto :lp_fail

:lp_fail
endlocal
exit /b 1

:lp_done
endlocal
exit /b 0
