[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md)

# miMind Sync Script (`m_MM_sync`)

2つのローカルフォルダ間で **miMind** のマインドマップデータ（`.mind` 等）を最新タイムスタンプ基準で自動判定し、`robocopy /MIR` でミラーリング同期する Windows バッチスクリプトです。

## 主な機能

- **全ファイル走査による最新判定**：フォルダ自体の更新日時に左右されず、配下の全ファイルを再帰走査して最新更新ファイルを持つ側を同期元（Source）に自動決定します。
- **片方向ミラーリング同期**：Windows 標準の `robocopy /MIR` を使用し、追加・更新・削除を含む高速なミラー同期を実行します。
- **変更なし時の自動スキップ**：両フォルダの最新ファイル日時が一致している場合（または双方が空の場合）はコピー処理を行わず終了します。
- **文字化けしない UTF-8 ログ追記**：日本語のフォルダ名・ファイル名を含む `robocopy` 出力を BOM なし UTF-8 に変換してログファイルへ追記します。
- **ローカル設定の分離**：個人アカウント名を含むパス設定を `config.local.bat`（Git 非追跡）に分離し、安全にリポジトリ管理できます。

## 動作環境・前提条件

- **OS**：Windows 10 / Windows 11（日本語ロケール `YYYY/MM/DD HH:MM` 24時間表記を想定）
- **必須コマンド**：`cmd.exe`、`robocopy.exe`、`powershell.exe`（すべて Windows 標準搭載・追加インストール不要）

## セットアップ／起動方法

1. 同梱の `config.example.bat` を同じフォルダに `config.local.bat` という名前でコピーします。
   ```cmd
   copy config.example.bat config.local.bat
   ```
2. `config.local.bat` をテキストエディタ（UTF-8・BOMなし推奨）で開き、`FOLDER1` と `FOLDER2` に同期したい2つのフォルダパスを設定します。
3. miMind 本体を終了した状態で、`run.bat` をダブルクリックまたはコマンドプロンプト／タスクスケジューラから実行します。
   ```cmd
   run.bat
   ```

## 設定項目

設定はすべて `config.local.bat` で行います（`config.local.bat` と `log.txt` は `.gitignore` により Git 管理対象外となります）。

| 変数名 | 必須 | 既定値 | 説明 |
| --- | :---: | --- | --- |
| `FOLDER1` | 必須 | なし | 同期対象フォルダ1（例：`C:\Users\<USER_A>\AppData\Roaming\CryptoBees\miMind\Maps`） |
| `FOLDER2` | 必須 | なし | 同期対象フォルダ2（例：`C:\Users\<USER_B>\AppData\Roaming\CryptoBees\miMind\Maps`） |
| `LOGFILE` | 任意 | `%~dp0log.txt` | ログ出力先パス。空文字（`set "LOGFILE="`）にするとログファイル出力を無効化します。 |

## 注意事項・制限事項

- **片方向ミラーリング（上書き・削除あり）**：ファイル単位の双方向マージではなく、最新ファイルが存在するフォルダ全体を正としてもう一方へ `robocopy /MIR` を実行します。未同期のまま両方のフォルダで別々のファイルを編集した場合、タイムスタンプが古い側の変更や追加ファイルは上書き・削除されます。
- **実行前のアプリ終了推奨**：miMind でマップファイルを開いたまま実行すると、ファイルロックにより `robocopy` がリトライ待機（30秒間隔）に入る場合があります。
- **タイムスタンプ比較の粒度とロケール**：バッチの `%%~ta` 文字列比較を使用しているため、比較粒度は分単位であり、OS の日時書式が `YYYY/MM/DD HH:MM`（ゼロ埋め24時間表記）の環境を前提としています。
- **バッチファイルの文字コード**：`.bat` ファイルを編集する場合は、必ず **UTF-8（BOMなし）＋ CRLF** で保存してください。
