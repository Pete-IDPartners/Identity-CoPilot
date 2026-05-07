@echo off
SETLOCAL
rem Copyright 2012-2025 Ping Identity Corporation. All Rights Reserved
::
rem This code is to be used exclusively in connection with Ping Identity
rem Corporation software or services. Ping Identity Corporation only offers
rem such software or services to legal entities who have entered into a
rem binding license agreement with Ping Identity Corporation.
::

:: Clear errorlevel
set ERRORLEVEL=

:: Set the OpenIDM Environment Variables
call %~dp0\bin\idmenv.bat %*
if %ERRORLEVEL% == 0 goto noError
echo Failed to configure OpenIDM environment, aborting
ENDLOCAL
exit /b 1

:noError

:: Clear errorlevel
set ERRORLEVEL=

::Set the OpenIDM Main class to be executed
set MAINCLASS=org.forgerock.openidm.shell.impl.Main

:: Execute Java with the applicable properties
pushd %OPENIDM_HOME%

java %LOGGING_CONFIG% -classpath "%OPENIDM_HOME%\bin\*;%OPENIDM_HOME%\bundle\*" -Didm.envconfig.dirs="%OPENIDM_HOME%/resolver/" %MAINCLASS% %*
popd

ENDLOCAL
exit /b %ERRORLEVEL%
