@echo off
setlocal

:: 설정 ========================
set MYSQL_USER=root
set MYSQL_PASS=sjyh2035
set MYSQL_DB=yj2503
set MYSQL_BIN="C:\Program Files\MySQL\MySQL Server 5.7\bin\mysqldump.exe"
set BACKUP_DIR=D:\Lyh_Swins\Work\D10.2\NIH_YJ\BackUp
set ZIP_EXE="C:\Program Files\7-Zip\7z.exe"
set KEEP_DAYS=180
:: =============================

:: 날짜 포맷 YYYYMMDD
for /f "tokens=2 delims==" %%I in ('"wmic os get LocalDateTime /value | findstr ="') do set "DATETIME=%%I"
set DATE=%DATETIME:~0,4%%DATETIME:~4,2%%DATETIME:~6,2%

:: 디렉토리 생성
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

:: 파일 경로 지정
set SQL_FILE=%BACKUP_DIR%\%MYSQL_DB%_%DATE%.sql
set ZIP_FILE=%BACKUP_DIR%\%MYSQL_DB%_%DATE%.zip

:: 백업 수행
echo 백업 시작: %DATE%
%MYSQL_BIN% -u%MYSQL_USER% -p%MYSQL_PASS% --routines --single-transaction --databases %MYSQL_DB% > "%SQL_FILE%"
if %ERRORLEVEL% NEQ 0 (
    echo 백업 실패
    goto END
)

:: 압축 (7-Zip 필요)
echo 압축 중...
%ZIP_EXE% a -tzip "%ZIP_FILE%" "%SQL_FILE%" >nul
if exist "%ZIP_FILE%" (
    del "%SQL_FILE%"
    echo 압축 완료: %ZIP_FILE%
) else (
    echo 압축 실패
)

:: 오래된 파일 삭제
echo %KEEP_DAYS%일 이상된 백업 파일 삭제 중...
forfiles /p "%BACKUP_DIR%" /s /m *.zip /d -%KEEP_DAYS% /c "cmd /c del /q @path"

:: 로그 출력
echo [%DATE%] Backup complete: %ZIP_FILE% >> "%BACKUP_DIR%\backup_log.txt"

:END
endlocal
