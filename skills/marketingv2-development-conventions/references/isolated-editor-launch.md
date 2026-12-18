# 审查编辑器启动与 Git 环境隔离

处理的是 Codex 启动编辑器时继承的 Git 运行时配置，不是工作区信任或 Git 仓库发现设置。工作区和编辑器用户配置都不变。

## 从首次启动请求预防

1. 先核对已有窗口。已确认对应的审查窗口且 Git 正常就复用；仅需打开另一项目时，在健康实例中另开工作区窗口，保留已有窗口。
2. 从 Codex 调用已核实的编辑器 CLI 打开新审查窗口时，**在发出第一次打开请求之前**，只从启动子进程环境移除 `GIT_CONFIG_COUNT`、`GIT_CONFIG_KEY_<n>`、`GIT_CONFIG_VALUE_<n>`。这三类变量是一组，不能只删空值。保留其他环境变量，包括 `GIT_CONFIG_GLOBAL` 和 `GIT_CONFIG_SYSTEM`。不修改当前进程、持久环境、Git 配置或 Codex 提交推送环境。
3. 沿用编辑器原有用户配置，不传 `--user-data-dir`、不创建空白配置或替换信任状态。传入目标工作区文件的绝对路径，不传业务子目录代替工作区。对于 CodeBuddy CN，使用安装提供的 `buddycn.cmd`，不要直接执行 GUI 程序。
4. 核对实际窗口和最新日志，确认加载了目标工作区，Git 识别了正确的 Worktree 和分支并能查询状态。启动脚本只报告发起请求，不证明成功打开或 Git 面板正常。

## Windows 启动脚本

由助手执行 [launch-review-editor.ps1](../scripts/launch-review-editor.ps1)（PowerShell 7+），传入现场核实的 CLI 路径和工作区文件。例：

```powershell
$cli = (Get-Command buddycn.cmd -CommandType Application -ErrorAction Stop).Source
& $launchScript -EditorPath $cli -WorkspacePath $workspaceFile -NewWindowFlag '--new-window'
```

`$launchScript` 是上述脚本的绝对路径，`$workspaceFile` 是核对过的工作区文件绝对路径。其他编辑器仅在确认支持同样的参数形状时使用此脚本，并传入其自身的新窗口参数；不兼容时使用编辑器自己的工作区打开机制和等效的子进程环境过滤，不照搬 CodeBuddy 参数。

## 已在运行的故障实例

- CLI 可能把请求转交给正在运行的编辑器；清理 CLI 子进程环境不能保证改变已运行实例。日志显示 `git rev-parse` 或 `git status` 报 `missing config value GIT_CONFIG_VALUE_<n>` 等缺项错误时，不能仅因 `--new-window` 或 CLI 退出成功就视为已恢复。
- 如果确定目标工作区已由持续报错的旧实例接管，不再用同一方式反复开窗，不擅自关闭用户窗口，不要求用户手动重启或清理环境。保留 Worktree，说明 Git 面板未恢复，并提供实际变更清单及 Git 差异入口。下次由 Codex 真正启动编辑器新进程时按上面的预防流程执行。
