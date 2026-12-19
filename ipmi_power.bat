
@echo off
setlocal

set "ipmi_user=<USERNAME>"
set "ipmi_pass=<PASSWORD>"
set "ipaddr=<IP_ADDRESS>"

set "action=%~1"
set "interactive=0"

if "%action%"=="" (
    set "interactive=1"
    set /p "action=Enter action (start/stop): "
)

if /I "%action%"=="start" (
    set "power_cmd=1%%2C1"
) else if /I "%action%"=="stop" (
    set "power_cmd=1%%2C0"
) else (
    echo Invalid action: "%action%". Only "start" or "stop" are allowed.
    if "%interactive%"=="1" pause
    exit /b 1
)

echo Executing "%action%" on %ipaddr%...

curl -s -c cookies.txt -X POST "http://%ipaddr%/cgi/login.cgi" -H "Content-Type: application/x-www-form-urlencoded" --data-raw "name=%ipmi_user%&pwd=%ipmi_pass%" >nul

curl -s -X POST "http://%ipaddr%/cgi/ipmi.cgi" -H "Accept: text/javascript, text/html, application/xml, text/xml, */*" -H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" -H "Origin: http://%ipaddr%" -H "Referer: http://%ipaddr%/cgi/url_redirect.cgi?url_name=sys_info" -H "X-Prototype-Version: 1.5.0" -H "X-Requested-With: XMLHttpRequest" -b cookies.txt -b "langSetFlag=0; language=English; mainpage=system; subpage=sys_info" --data-raw "POWER_INFO.XML=(%power_cmd%)"

echo.
if "%interactive%"=="1" pause
endlocal
