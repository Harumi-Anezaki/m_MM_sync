[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md)

# miMind Sync Script (`m_MM_sync`)

一款轻量级 Windows 批处理脚本，用于在两个本地 **miMind** 思维导图文件夹之间自动比较最新文件时间戳，并使用 `robocopy /MIR` 将较新的一侧镜像同步至较旧的一侧。

## 主要功能

- **全文件扫描判定最新一侧**：递归扫描两个文件夹下的全部文件，不受文件夹自身修改时间干扰，自动将包含最新修改文件的一侧设为同步源（Source）。
- **单向镜像同步**：调用 Windows 内置的 `robocopy /MIR` 高速完成新增、更新与多余文件清理。
- **一致状态自动跳过**：当两侧最新文件时间戳一致（或两侧均为空）时，自动跳过复制操作并结束。
- **无乱码 UTF-8 日志追加**：将包含多语言路径与文件名的 `robocopy` 输出转换为无 BOM 的 UTF-8 编码并追加写入日志文件。
- **本地配置隔离**：将包含个人账户名的本地路径配置分离至 `config.local.bat`（Git 忽略追踪），确保仓库干净且可安全托管。

## 运行环境与前提条件

- **操作系统**：Windows 10 / Windows 11（需系统日期时间格式为 `YYYY/MM/DD HH:MM` 24 小时补零格式）
- **内置工具**：`cmd.exe`、`robocopy.exe`、`powershell.exe`（均为 Windows 系统自带，无需安装额外运行环境）

## 安装与使用方法

1. 将同目录下的 `config.example.bat` 复制为 `config.local.bat`。
   ```cmd
   copy config.example.bat config.local.bat
   ```
2. 使用文本编辑器（推荐无 BOM 的 UTF-8 编码）打开 `config.local.bat`，在 `FOLDER1` 与 `FOLDER2` 中填写需要同步的两个文件夹路径。
3. 确保已关闭 miMind 主程序后，双击运行 `run.bat`，或通过命令提示符／Windows 任务计划程序执行。
   ```cmd
   run.bat
   ```

## 配置项说明

所有环境相关路径均在 `config.local.bat` 中配置（`config.local.bat` 与 `log.txt` 已通过 `.gitignore` 排除在 Git 追踪之外）。

| 变量名 | 必填 | 默认值 | 说明 |
| --- | :---: | --- | --- |
| `FOLDER1` | 必填 | 无 | 同步目标文件夹 1（例：`C:\Users\<USER_A>\AppData\Roaming\CryptoBees\miMind\Maps`） |
| `FOLDER2` | 必填 | 无 | 同步目标文件夹 2（例：`C:\Users\<USER_B>\AppData\Roaming\CryptoBees\miMind\Maps`） |
| `LOGFILE` | 可选 | `%~dp0log.txt` | 日志输出文件路径。设为空字符串（`set "LOGFILE="`）可关闭日志文件输出。 |

## 注意事项与限制

- **单向镜像覆盖与删除风险**：本工具以最新文件所在的整个文件夹为准执行 `robocopy /MIR`，而非逐文件双向合并。若在未同步状态下分别修改了两侧文件夹中的不同文件，时间戳较旧一侧的修改或新增文件将被覆盖或删除。
- **建议同步前关闭应用**：若 miMind 正在占用导图文件，文件锁定可能导致 `robocopy` 进入重试等待（间隔 30 秒）。
- **时间戳比较粒度与区域格式**：脚本使用批处理 `%%~ta` 进行字符串比较，时间粒度为分钟级，且依赖操作系统日期时间格式为 `YYYY/MM/DD HH:MM`（24 小时补零）。
- **批处理文件编码要求**：编辑 `.bat` 文件时，请务必保存为 **UTF-8（无 BOM）+ CRLF** 格式。
