@ECHO OFF
WHERE gradle >NUL 2>&1
IF %ERRORLEVEL% EQU 0 (
  gradle %*
) ELSE (
  ECHO Gradle is required. Install Gradle to run this command.
  EXIT /B 1
)
