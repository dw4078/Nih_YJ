@echo off
setlocal

:: 인자가 없으면 오늘 날짜를 yymmdd 형식으로 사용
if "%~1"=="" (
    for /f %%a in ('powershell -Command "Get-Date -Format yyMMdd"') do set "DATE_SUFFIX=%%a"
) else (
    set "DATE_SUFFIX=%~1"
)

:: 압축 파일 이름 구성
set "ARCHIVE_NAME=002t_%DATE_SUFFIX%.zip"

:: WinRAR 경로 (필요 시 수정)
set "WINRAR_PATH=C:\Program Files\WinRAR\WinRAR.exe"

:: 압축 실행
"%WINRAR_PATH%" a -afzip -r "%ARCHIVE_NAME%" "002" "Data" "Doc" "Exe\Image"

echo 압축 완료: %ARCHIVE_NAME%
pause
