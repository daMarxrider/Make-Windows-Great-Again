@echo off

REM Get the path to the current folder in which this is running.  This will include the terminal backslash on the path.  See the 
REM documentation for the FOR command near the end for details on the series of environment variables using tilde and letter(s)
SET CURDIR=%~dp0
SET LOGFILE=%CURDIR%GetSafeModeSound.log


REM Check to see if the keys needed already exist.  Each will be checked in succession, and if it doesn't exist then 
REM attempt to create it and set its value.


REM The key {4D36E96C-E325-11CE-BFC1-08002BE10318} is the first that must be present.

REG QUERY HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\{4D36E96C-E325-11CE-BFC1-08002BE10318} > %LOGFILE% 2>&1 && (
       ECHO.
       ECHO The master key to allow sound in Safe Mode is already present on your system.  Will attempt to set ownership, permissions, and value to allow sound in safe mode.
       ECHO If that is successful, will continue on to check for presence or absence of other related keys.
       ) || (
       ECHO.
       ECHO The QUERY on the master sound key, {4D36E96C-E325-11CE-BFC1-08002BE10318}, indicates it is absent. 
       ECHO Now attempting to create it and set its value.
       REG ADD HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\{4D36E96C-E325-11CE-BFC1-08002BE10318} ^
                      /ve /t REG_SZ /d "Sound, video and game controllers" /f >> %LOGFILE% 2>&1 && (
                ECHO.
                ECHO {4D36E96C-E325-11CE-BFC1-08002BE10318} key created and value set successfully.
                ECHO Now proceeding to check for presence or absence of other related keys.
                ) || (
                ECHO.
                ECHO Error creating necessary key and setting value.  Sound will not be available in Safe Mode.  Aborting.
                PAUSE
                EXIT 1
                )
         )

REM Find out whether we're running on a 64-bit or 32-bit system, and choose SetACL executable accordingly
REM The environment variable %PROGRAMFILES(x86)% is only defined on 64-bit systems, otherwise it's a 32-bit system
IF DEFINED PROGRAMFILES(x86)  (
      SET EACLCMD="%CURDIR%64-bit\SetACL.exe"
) ELSE (
      SET EACLCMD="%CURDIR%32-bit\SetACL.exe"
)

REM Use the appropriate SetACL utility from https://helgeklein.com to reset the owner of the key that needs to be deleted and recreated
REM so that it is owned by the Administrators group (represented by the SID S-1-5-32-544, which is the same no matter what 
REM language is being used on the system being tweaked).



REM Stick a blank line in before whatever will be written out by the SetACL command
ECHO.
ECHO Setting ownership on {4D36E96C-E325-11CE-BFC1-08002BE10318} registry key to Administrators Group
%EACLCMD% ^
-on "HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\{4D36E96C-E325-11CE-BFC1-08002BE10318}" ^
-ot reg -actn setowner -ownr "n:S-1-5-32-544"
IF %ERRORLEVEL% NEQ 0 (
       ECHO.
       ECHO SetACL returned error code:  %ERRORLEVEL%
       ECHO Registry key ownership could not be set to Administrator Group.  Aborting after message is presented.
       PAUSE
       EXIT 1
)

REM Now use SetACL to grant Full Control to the Administrators group on the key so that it can be deleted and re-created
REM Stick a blank line in before whatever will be written out by the SetACL command
ECHO.
ECHO Setting Full Control on {4D36E96C-E325-11CE-BFC1-08002BE10318} registry key to Administrators Group
%EACLCMD% ^
-on "HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\{4D36E96C-E325-11CE-BFC1-08002BE10318}" ^
-ot reg -actn ace -ace "n:S-1-5-32-544;p:full"
IF %ERRORLEVEL% NEQ 0 (
       ECHO.
       ECHO SetACL returned error code:  %ERRORLEVEL%
       ECHO Registry key permission could not be set to Full Control for Administrator Group.  Aborting after message is presented.
       PAUSE
       EXIT 1
)


REM Stick a blank line in before whatever will be written out by the SetACL command
ECHO.
ECHO Deleting {4D36E96C-E325-11CE-BFC1-08002BE10318} registry key prior to recreating it with the needed value

REG DELETE HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\{4D36E96C-E325-11CE-BFC1-08002BE10318} /va /f >> %LOGFILE% 2>&1
IF %ERRORLEVEL% NEQ 0 (
       ECHO.
       ECHO Registry key Delete failed, returning error %ERRORLEVEL%.  Aborting after message is presented.
       PAUSE
       EXIT 1
)


REM Add the key back, with the (Default) value set to be "Sound, video and game controllers"
REM This will allow sound to be on when booting into Safe Mode on the computer

ECHO.
ECHO Creating {4D36E96C-E325-11CE-BFC1-08002BE10318} registry key with value of "Sound, video and game controllers"
REG ADD HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\{4D36E96C-E325-11CE-BFC1-08002BE10318} ^
 /ve /t REG_SZ /d "Sound, video and game controllers" /f >> %LOGFILE% 2>&1
IF %ERRORLEVEL% NEQ 0 (
       ECHO.
       ECHO Registry key Add failed, returning error %ERRORLEVEL%.  Aborting after message is presented.
       PAUSE
       EXIT 1
)

REG QUERY HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\AudioEndpointBuilder >> %LOGFILE% 2>&1 && (
       ECHO.
       ECHO The AudioEndpointBuilder key is already present on your system.
       ECHO Now proceeding to check for presence or absence of other related keys.
       ) || (       
       ECHO.
       ECHO The QUERY on the AudioEndpointBuilder key indicates it is absent on your system.
       ECHO Now attempting to create it and set its value.
       REG ADD HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\AudioEndpointBuilder ^
                      /ve /t REG_SZ /d "Service" /f >> %LOGFILE% 2>&1 && (
                ECHO.
                ECHO AudioEndpointBuilder key created and value set successfully.
                ECHO Now proceeding to check for presence or absence of other related keys.
                ) || (
                ECHO.
                ECHO Error creating AudioEndpointBuilder key and setting value.  Sound will not be available in Safe Mode.  Aborting.
                PAUSE
                EXIT 1
                )
        )

REG QUERY HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\AudioSrv >> %LOGFILE% 2>&1 && (
       ECHO.
       ECHO The AudioSrv key is already present on your system.
       ECHO Now proceeding to check for presence or absence of other related keys.
       ) || (
       ECHO.
       ECHO The QUERY on the AudioSrv key indicates it is absent on your system.
       ECHO Now attempting to create it and set its value.
       REG ADD HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\AudioSrv ^
                      /ve /t REG_SZ /d "Service" /f >> %LOGFILE% 2>&1 && (
                ECHO.
                ECHO AudioSrv key created and value set successfully.
                ECHO Now proceeding to check for presence or absence of MMCSS key, the final one needed.
                ) || (
                ECHO.
                ECHO Error creating AudioSrv key and setting value.  Sound will not be available in Safe Mode.  Aborting.
                PAUSE
                EXIT 1
                )
        )

REG QUERY HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\MMCSS >> %LOGFILE% 2>&1 && (
       ECHO.
       ECHO The MMCSS key is already present on your system.
       ECHO All key checks complete.  Sound should be available when booting into Safe Mode with Networking.
       ) || (
       ECHO.
       ECHO The QUERY on the MMCSS key indicates it is absent on your system.
       ECHO Now attempting to create it and set its value.
       REG ADD HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\MMCSS ^
                      /ve /t REG_SZ /d "Service" /f >> %LOGFILE% 2>&1 && (
                ECHO.
                ECHO MMCSS key created and value set successfully.
                ECHO All key checks complete.  Sound should be available when booting into Safe Mode with Networking.
                ) || (
                ECHO.
                ECHO Error creating MMCSS key and setting value.  Sound will not be available in Safe Mode.  Aborting.
                PAUSE
                EXIT 1
                )
        )


ECHO.
ECHO Registry configured successfully for sound in Safe Mode with Networking.
PAUSE
EXIT 0
