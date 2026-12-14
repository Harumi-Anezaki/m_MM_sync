[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md)

# miMind Sync Script (`m_MM_sync`)

A lightweight Windows batch script that automatically compares the newest file timestamps across two local **miMind** map folders and mirrors the newer folder to the older one using `robocopy /MIR`.

## Features

- **Recursive Newest-File Detection**: Scans all files inside both folders rather than relying on folder-level timestamps, automatically selecting the folder with the most recently modified file as the sync source.
- **One-Way Mirror Sync**: Uses Windows built-in `robocopy /MIR` for fast mirroring, including file additions, updates, and deletions.
- **No-Op Skip When In Sync**: Skips `robocopy` execution automatically when both folders share the same newest file timestamp (or when both are empty).
- **Clean UTF-8 Log Appending**: Converts `robocopy` Unicode log output into UTF-8 (without BOM) so non-ASCII folder and file names are logged without mojibake.
- **Isolated Local Configuration**: Keeps user-specific local paths in `config.local.bat` (excluded from Git) so the repository stays clean and safe to share.

## Requirements

- **OS**: Windows 10 / Windows 11 (assumes `YYYY/MM/DD HH:MM` 24-hour zero-padded system date/time format)
- **Built-in Tools**: `cmd.exe`, `robocopy.exe`, and `powershell.exe` (all included with Windows; no external runtime required)

## Installation & Usage

1. Copy `config.example.bat` to `config.local.bat` in the same directory.
   ```cmd
   copy config.example.bat config.local.bat
   ```
2. Open `config.local.bat` in a text editor (UTF-8 without BOM recommended) and set `FOLDER1` and `FOLDER2` to the two target folder paths.
3. Close miMind if running, then run `run.bat` via double-click, Command Prompt, or Windows Task Scheduler.
   ```cmd
   run.bat
   ```

## Configuration

All environment-specific paths are configured in `config.local.bat` (both `config.local.bat` and `log.txt` are ignored by `.gitignore`).

| Variable | Required | Default | Description |
| --- | :---: | --- | --- |
| `FOLDER1` | Yes | None | Target sync folder 1 (e.g., `C:\Users\<USER_A>\AppData\Roaming\CryptoBees\miMind\Maps`) |
| `FOLDER2` | Yes | None | Target sync folder 2 (e.g., `C:\Users\<USER_B>\AppData\Roaming\CryptoBees\miMind\Maps`) |
| `LOGFILE` | No | `%~dp0log.txt` | Path to the log file. Set to empty (`set "LOGFILE="`) to disable file logging. |

## Notes & Limitations

- **Latest-Folder-Wins Mirroring (Overwrites & Deletions)**: This tool performs folder-level mirroring (`robocopy /MIR`), not file-by-file bidirectional merging. If different files are edited in both folders before syncing, changes or extra files in the folder with the older timestamp will be overwritten or deleted.
- **Close miMind Before Syncing**: If map files are locked by an open miMind instance, `robocopy` may enter a retry wait loop (30-second interval).
- **Timestamp Granularity & Locale**: Timestamp comparison relies on `cmd.exe` `%%~ta` lexicographical comparison at minute granularity and assumes a `YYYY/MM/DD HH:MM` (zero-padded 24-hour) OS locale format.
- **Batch File Encoding**: When editing `.bat` files, always save them as **UTF-8 (without BOM) + CRLF**.
