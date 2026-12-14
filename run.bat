@echo off
setlocal enabledelayedexpansion
for /f "tokens=2 delims=:" %%c in ('chcp') do set "_ORIG_CP=%%c"
set "_ORIG_CP=!_ORIG_CP: =!"
chcp 65001 >nul

REM --- ここから設定 ---

REM 同期対象のフォルダ1
set "FOLDER1=C:\Users\aneha\AppData\Roaming\CryptoBees\miMind\Maps"

REM 同期対象のフォルダ2
set "FOLDER2=C:\Users\aneha_pm9zolx\AppData\Roaming\CryptoBees\miMind\Maps"

REM ログファイルのパス
set "LOGFILE=C:\AAAAA_many\dev\m_MM_sync\log.txt"

REM --- 設定はここまで ---

echo ==================================================
echo miMind Sync Script Started at %date% %time%
echo ==================================================
echo.

REM --- 各フォルダ内の最新「ファイル」のタイムスタンプを取得 ---
REM 元のロジック(A.bat)はフォルダ自体のタイムスタンプに影響される可能性があったため、
REM 全ファイルを走査して比較する確実なロジック(B.bat)に変更。

set "TIMESTAMP1="
set "TIMESTAMP2="

echo Searching for the newest file in FOLDER1...
if exist "%FOLDER1%\" (
    for /r "%FOLDER1%\" %%a in (*.*) do (
        if not defined TIMESTAMP1 (
            set "TIMESTAMP1=%%~ta"
        ) else (
            if "%%~ta" GTR "!TIMESTAMP1!" (
                set "TIMESTAMP1=%%~ta"
            )
        )
    )
)

echo Searching for the newest file in FOLDER2...
if exist "%FOLDER2%\" (
    for /r "%FOLDER2%\" %%a in (*.*) do (
        if not defined TIMESTAMP2 (
            set "TIMESTAMP2=%%~ta"
        ) else (
            if "%%~ta" GTR "!TIMESTAMP2!" (
                set "TIMESTAMP2=%%~ta"
            )
        )
    )
)

echo Folder 1 Newest File Timestamp: %TIMESTAMP1%
echo Folder 2 Newest File Timestamp: %TIMESTAMP2%
echo.

REM --- タイムスタンプを比較して同期方向を決定 (このセクションはA.batと同じ) ---
if "%TIMESTAMP1%" == "%TIMESTAMP2%" (
    echo Folders are already in sync or both are empty. No action needed.
    if defined LOGFILE (
        echo; >> "%LOGFILE%"
        echo ============================================================================== >> "%LOGFILE%"
        echo Sync checked at %date% %time% - Folders are already in sync. No action taken. >> "%LOGFILE%"
        echo ============================================================================== >> "%LOGFILE%"
    )
    goto :end
)
if not defined TIMESTAMP1 (
    echo Folder 1 is empty, Folder 2 has files. Syncing from 2 to 1.
    set "SOURCE=%FOLDER2%"
    set "DEST=%FOLDER1%"
    goto :sync
)
if not defined TIMESTAMP2 (
    echo Folder 2 is empty, Folder 1 has files. Syncing from 1 to 2.
    set "SOURCE=%FOLDER1%"
    set "DEST=%FOLDER2%"
    goto :sync
)
if "%TIMESTAMP1%" gtr "%TIMESTAMP2%" (
    echo Folder 1 is newer. Syncing from 1 to 2.
    set "SOURCE=%FOLDER1%"
    set "DEST=%FOLDER2%"
    goto :sync
)
if "%TIMESTAMP2%" gtr "%TIMESTAMP1%" (
    echo Folder 2 is newer. Syncing from 2 to 1.
    set "SOURCE=%FOLDER2%"
    set "DEST=%FOLDER1%"
    goto :sync
)
echo Could not determine sync direction. No action taken.
goto :end

:sync
echo --- Starting Sync ---
echo  Source:      "%SOURCE%"
echo  Destination: "%DEST%"
echo ---------------------
echo.

REM --- robocopyによる同期実行 (ログはUTF-8で追記) ---
if defined LOGFILE (
    REM ログファイルにヘッダーを追記
    echo; >> "%LOGFILE%"
    echo ============================================================================== >> "%LOGFILE%"
    echo Sync executed at %date% %time% >> "%LOGFILE%"
    echo   Source:      "%SOURCE%" >> "%LOGFILE%"
    echo   Destination: "%DEST%" >> "%LOGFILE%"
    echo ------------------------------------------------------------------------------ >> "%LOGFILE%"

    set "TMPLOG=%TEMP%\mm_sync_!RANDOM!_!RANDOM!.log"
    chcp 932 >nul
    robocopy "%SOURCE%" "%DEST%" /MIR /R:1000000 /W:30 /NP /NDL /XJ /TEE /UNILOG:"!TMPLOG!"
    chcp 65001 >nul
    if exist "!TMPLOG!" (
        powershell -NoProfile -Command "$u8 = New-Object System.Text.UTF8Encoding($false); $txt = [System.IO.File]::ReadAllText($env:TMPLOG, [System.Text.Encoding]::Unicode); [System.IO.File]::AppendAllText($env:LOGFILE, $txt, $u8)"
        del /f /q "!TMPLOG!" >nul 2>&1
    )
) else (
    REM ログファイルなしの場合
    chcp 932 >nul
    robocopy "%SOURCE%" "%DEST%" /MIR /R:1000000 /W:30 /NDL /XJ
    chcp 65001 >nul
)

echo.
echo Sync complete.

:end
echo.
echo Script Finished at %date% %time%
echo ==================================================
if defined _ORIG_CP chcp !_ORIG_CP! >nul
endlocal
