# AGENTS.md

## 1. Project Core（地図と絶対制約）

### プロジェクト概要
- **名称**：miMind Sync Script (`m_MM_sync`)
- **種別**：`standard`（Windows バッチスクリプト単一構成のローカルフォルダ同期CLIツール）
- **目的**：マインドマップアプリ **miMind** のマップ保存フォルダ2拠点（同一PC内の別ユーザープロファイルやバックアップ先フォルダ等）間で、配下ファイルの最新更新タイムスタンプを比較し、新しい側から古い側へ `robocopy /MIR` で片方向ミラーリング同期を行う。

### ディレクトリ構成
```text
.
├── run.bat              # 同期実行メインスクリプト（単一完結）
├── config.example.bat   # ローカル設定ファイルの雛形（個人パス記載禁止）
├── config.local.bat     # 実行環境固有のパス設定（Git非追跡・.gitignore対象）
├── log.txt              # 同期実行ログ（Git非追跡・.gitignore対象）
├── AGENTS.md            # AIエージェント共通規約・プロジェクト地図（本書）
├── docs/
│   ├── SPEC.md          # 実装済み機能・設定・動作仕様（事実ベース）
│   ├── DECISIONS.md     # 設計判断ログ・Non-Goals・改善バックログ
│   └── VERIFY.md        # 変更後のスモーク検証・シークレット検査手順
├── README.md            # 英語版 README
├── README.ja.md         # 日本語版 README
└── README.zh-CN.md      # 簡体字中国語版 README
```

### 詳細ドキュメント参照先
- 仕様・設定項目：[docs/SPEC.md](docs/SPEC.md)
- 設計判断・Non-Goals・負債バックログ：[docs/DECISIONS.md](docs/DECISIONS.md)
- 検証・シークレット検査手順：[docs/VERIFY.md](docs/VERIFY.md)

### 絶対禁止事項（Guardrails）
1. **シークレット・個人パスのハードコード禁止**：APIキー・トークン類はもちろん、`C:\Users\<ユーザー名>\...` などのローカルPC固有の絶対パスを Git 追跡対象ファイル（`run.bat`, `config.example.bat`, `AGENTS.md`, `docs/*`, `README*`）へ記載しない。
2. **公開クリーン原則**：リポジトリ内に `.agents/` やローカル専用フック設定を作成しない。
3. **破壊的変更の防止**：本ツールは `robocopy /MIR`（同期先にのみ存在するファイルの削除を伴うミラーリング）を実行するため、明示的な承認なしに同期方向の判定条件や `robocopy` オプションを変更しない。
4. **Non-Goals の遵守**：`docs/DECISIONS.md` に記載された「意図的に実装しない方針」を勝手に実装しない。

---

## 2. Coding & CLI Conventions（実装規約）

現行コードの多数派パターンを基準として以下に凍結する。

### 文字コード・改行コード（最重要）
- `.bat` ファイルは必ず **UTF-8（BOMなし）＋ CRLF（`\r\n`）** で保存する。
  - **Do**：UTF-8 without BOM + CRLF を維持する。
  - **Don't**：UTF-8 with BOM（1行目の `@echo off` が文字化けして実行エラーになる）や LF 単体改行（バッチのラベル・`for` ブロック解析崩れの原因になる）で保存しない。

### コードページ制御パターン
- バッチ冒頭で現在のコードページを `_ORIG_CP` に退避した上で `chcp 65001 >nul` に切り替える。
- `robocopy` 実行直前のみ `chcp 932 >nul` に一時切り替え（日本語出力の文字化け回避）、実行直後に `chcp 65001 >nul` へ戻す。
- スクリプト終了時（`:end`）に `_ORIG_CP` が定義されていれば元のコードページへ復元する。

### 命名規則・変数管理
- **Do**：
  - 設定変数・状態変数は `UPPER_SNAKE_CASE`（`FOLDER1`, `FOLDER2`, `LOGFILE`, `TIMESTAMP1`, `TIMESTAMP2`, `SOURCE`, `DEST`, `TMPLOG`）とする。
  - 内部退避用の一時変数は先頭アンダースコア（`_ORIG_CP`）とする。
  - 代入は必ず `set "VAR=value"` 形式でクォートし、余分な末尾スペース混入を防ぐ。
  - `setlocal enabledelayedexpansion` を有効化し、`if` / `for` ブロック内で変化する変数は `!VAR!` で参照する。
- **Don't**：
  - クォートなしの `set VAR=value` を使わない。

### 状態管理の正本
- **設定の正本**：環境固有のパス（`FOLDER1`, `FOLDER2`, 任意の `LOGFILE`）は `config.local.bat`（Git非追跡）のみを正本とする。
- **同期状態の正本**：独自のDBや状態ファイルは持たず、実行時点における `FOLDER1` / `FOLDER2` 配下ファイルの更新タイムスタンプ（ファイルシステム自体）を唯一の状態正本とする。

### CLI出力・コメントのトーン基準
- **コンソール出力（`echo`）およびログヘッダー**：英語で統一する（例：`Searching for the newest file in FOLDER1...`, `Sync complete.`）。
- **コード内コメント（`REM`）**：日本語で意図・背景を簡潔に記述する。

### ファイル分割・依存関係の閾値
- OS標準機能（`cmd.exe`, `robocopy.exe`, `powershell.exe`）のみで動作する単一スクリプト構成（300行未満目安）を維持し、Node.js や Python 等の追加ランタイム依存を持ち込まない。
