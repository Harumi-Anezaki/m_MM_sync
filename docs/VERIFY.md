# 検証・スモークテスト手順（VERIFY）

コードやドキュメントを変更した際は、完了前に以下の検査を実行する。

## 1. シークレット＆個人パス検査（必須）

1. **共通シークレット検査スクリプトの実行**：
   ```powershell
   python "$HOME/.gemini/config/scripts/check_secrets.py" --all
   ```
   - `No hardcoded secrets detected.` が出力され、終了コードが `0` であることを確認する。

2. **Git追跡対象ファイルの個人パス混入チェック**：
   `config.local.bat` と `log.txt` を除く全ファイルに、ローカル個人パス（`C:\Users\<USER>\...` の実名アカウント等）が含まれていないことを確認する。
   ```powershell
   Get-ChildItem -Recurse -File |
     Where-Object { $_.Name -notin @('config.local.bat', 'log.txt') -and $_.Extension -ne '.log' } |
     Select-String -Pattern 'C:\\Users\\(?!<)'
   ```
   - 出力結果が **0件（空）** であることを確認する。

---

## 2. バッチファイルの文字コード・改行コード検査（`.bat` 編集時必須）

`.bat` ファイルが **BOMなし UTF-8** かつ **CRLF** であることを確認する。

```powershell
Get-ChildItem -Filter *.bat | ForEach-Object {
  $b = [System.IO.File]::ReadAllBytes($_.FullName)
  $hasBom = ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)
  $text = [System.Text.Encoding]::UTF8.GetString($b)
  $hasLfOnly = ($text -replace "`r`n", "") -match "`n"
  [PSCustomObject]@{ Name = $_.Name; HasUtf8Bom = $hasBom; HasBareLf = $hasLfOnly }
}
```
- 全 `.bat` ファイルで `HasUtf8Bom = False` かつ `HasBareLf = False` であること。

---

## 3. 同期動作スモークテスト手順（本番フォルダ保護のため一時フォルダで実施）

> **注意**：本番の miMind マップフォルダで直接テストすると `/MIR` により意図しない上書き・削除が起きる可能性があるため、必ず `%TEMP%` 等の一時テストフォルダを `config.local.bat` に一時指定して検証する。

1. テスト用の空フォルダ2つ（例：`%TEMP%\mm_test_1`, `%TEMP%\mm_test_2`）を作成し、片方にダミーファイル `sample.mind` を配置する。
2. `config.local.bat` の設定対象を一時フォルダへ向け、`run.bat` を実行する。
3. **確認ポイント**：
   - 初回実行：ファイルがある側から空フォルダ側へ `sample.mind` がコピーされ、`log.txt` に文字化けのない UTF-8 でログが追記されること。
   - 2回目連続実行：`Folders are already in sync or both are empty. No action needed.` と判定され、`robocopy` がスキップされること。
   - 設定未配置テスト：`config.local.bat` が存在しない状態で実行した際、誤って `robocopy` が走らず設定案内エラーを表示して安全に終了すること。
4. テスト完了後、`config.local.bat` を元の設定に戻し、一時テストフォルダを削除する。
