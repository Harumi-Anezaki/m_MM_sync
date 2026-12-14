REM --- ローカル環境設定雛形 (config.example.bat) ---
REM このファイルを config.local.bat にコピーし、実際のフォルダパスを設定してください。
REM 文字コードは UTF-8 (BOMなし) + CRLF で保存してください。

REM 同期対象のフォルダ1 (必須)
REM 例: set "FOLDER1=C:\Users\<USER_A>\AppData\Roaming\CryptoBees\miMind\Maps"
set "FOLDER1="

REM 同期対象のフォルダ2 (必須)
REM 例: set "FOLDER2=C:\Users\<USER_B>\AppData\Roaming\CryptoBees\miMind\Maps"
set "FOLDER2="

REM ログファイルのパス (任意: コメントアウト時は run.bat と同階層の log.txt、空文字指定でログ出力無効)
REM set "LOGFILE=%~dp0log.txt"
