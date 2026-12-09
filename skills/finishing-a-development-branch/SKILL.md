---
name: finishing-a-development-branch
description: 在实现完成、测试全部通过，需要决定如何集成开发成果时使用，负责核验工作区与基准分支、提供交付选项并执行相应收尾。
---

# 开发分支收尾

## 概述

**核心原则：** 验证测试 → 检测环境 → 提供选项 → 执行选择 → 清理。

**开始时说明：** “我正在使用 finishing-a-development-branch 技能完成本次开发收尾。”

## 步骤 1：验证测试

运行项目的完整测试套件（`npm test` / `cargo test` / `pytest` / `go test ./...`）。

**测试失败时，** 报告失败并停止；只有测试全部通过后，才提供交付选项：

```text
测试失败（<N> 项），完成收尾前需要先修复：

[列出失败项]
```

**测试通过时：** 继续步骤 2。

## 步骤 2：检测环境

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
# 仍在当前工作区时记录路径；步骤 5 会切换目录，步骤 6 清理时需要使用此值
WORKTREE_PATH=$(git rev-parse --show-toplevel)
```

根据环境决定提供哪些选项，以及如何清理：

| 状态 | 交付选项 | 清理方式 |
|------|----------|----------|
| `GIT_DIR == GIT_COMMON`，普通仓库 | 标准 3 项 | 无需清理 Worktree |
| `GIT_DIR != GIT_COMMON`，命名分支 | 标准 3 项 | 按工作区来源处理，见步骤 6 |
| `GIT_DIR != GIT_COMMON`，分离 HEAD | 精简 2 项，不提供合并选项 | 外部环境管理，保留工作区 |

## 步骤 3：确定基准分支

基准分支是本次开发最初分出的分支，通常可以从计划、对话或当前分支的上游信息中确定。尚不明确时询问：“这个开发分支是从 <推测的基准分支> 分出来的，对吗？”合并前必须确认，避免合并到错误的基准分支。

## 步骤 4：提供交付选项

**普通仓库和命名分支 Worktree，严格提供以下 3 项：**

```text
实现已完成，你希望如何处理？

1. 在本地合并回 <base-branch>
2. 推送并创建 Pull Request（合并请求）
3. 保留分支现状，稍后处理

请选择。
```

**分离 HEAD，严格提供以下 2 项：**

```text
实现已完成。当前为分离 HEAD，工作区由外部环境管理。

1. 推送为新分支并创建 Pull Request（合并请求）
2. 保留现状，稍后处理

请选择。
```

按上述内容提供简洁选项，不自行增减。只有用户明确要求丢弃成果时，才进入后文的“用户要求丢弃成果时”流程。等待用户答复，由用户决定如何集成成果。

## 步骤 5：执行选择

### 选项 1：本地合并

```bash
# 获取主仓库根目录，确保当前工作目录位于可安全执行清理的位置
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"

# 先合并，确认成功后再删除任何内容
git checkout <base-branch>
git pull
git merge <feature-branch>

# 对合并结果执行测试
<test command>
```

合并后的测试失败时，停止操作，保留 Worktree 和分支并排查。此时尚未推送，合并仍在本地，可以恢复。

合并结果测试通过后，先按步骤 6 清理 Worktree，再删除开发分支：

```bash
git branch -d <feature-branch>
```

### 选项 2：推送并创建 PR

```bash
git push -u origin <feature-branch>
# 分离 HEAD 时，为远端的新分支指定名称：
# git push origin HEAD:refs/heads/<new-branch>
```

随后使用代码托管平台的工具，针对 `<base-branch>` 创建 Pull Request / Merge Request（合并请求）。有可用 CLI 时优先使用；也可使用托管平台在推送后提供的创建链接。遵循仓库已有的 PR 模板和约定，并向用户报告请求链接。

保留 Worktree，供用户继续处理 PR 反馈。

### 选项 3：保留现状

报告：“保留分支 `<name>`，Worktree 保留在 `<path>`。”

### 用户要求丢弃成果时

仅在用户明确要求丢弃成果时进入此流程。先请求确认：

```text
这会永久删除：
- 分支 <name>
- 全部提交：<commit-list>
- Worktree：<path>

请输入 discard 确认。
```

等待用户准确输入 `discard`。收到后执行：

```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"
```

随后按步骤 6 清理 Worktree，再强制删除开发分支：

```bash
git branch -D <feature-branch>
```

## 步骤 6：清理工作区

**仅在选项 1 或已确认丢弃成果时执行。** 选项 2 和选项 3 始终保留 Worktree。两种需要清理的流程均已切换到主仓库根目录；删除必须在目标 Worktree 之外执行，并使用步骤 2 在切换目录之前记录的 `GIT_DIR`、`GIT_COMMON` 和 `WORKTREE_PATH`。

**如果 `GIT_DIR == GIT_COMMON`：** 当前为普通仓库，无需清理 Worktree，流程结束。

**如果 `WORKTREE_PATH` 位于 `.worktrees/` 或 `worktrees/` 下：** 按 Superpowers 创建的 Worktree 处理，由本流程负责清理：

```bash
git worktree remove "$WORKTREE_PATH"
git worktree prune  # 清理失效的 Worktree 注册记录
```

**如果删除被拒绝**（`contains modified or untracked files`），说明其中存在尚未提交的计划、笔记或临时文件，可能没有其他副本。不得自行使用 `--force`。先列出文件，再请用户选择：

```bash
git -C "$WORKTREE_PATH" status --porcelain -uall
```

```text
Worktree 删除被拒绝，以下文件尚未提交：

<文件清单>

1. 清理前将这些文件提交到 <branch>
2. 将这些文件移到 <main repo root>
3. 删除这些文件，无法恢复

请选择。
```

执行用户选择后，再删除 Worktree。

**其他位置的工作区：** 由宿主环境管理，保留原目录。平台提供退出工作区的工具时，使用该工具。

## 速查表

| 选项 | 合并 | 推送 | 保留 Worktree | 删除开发分支 |
|------|------|------|---------------|--------------|
| 1. 本地合并 | 是 | 否 | 否 | 是 |
| 2. 创建 PR | 否 | 是 | 是 | 否 |
| 3. 保留现状 | 否 | 否 | 是 | 否 |
| 丢弃成果，仅限用户明确要求 | 否 | 否 | 否 | 是，强制删除 |

## 常见误区

| 说法 | 应遵循的规则 |
|------|--------------|
| “这次会话之前已经测过了。” | 对准备集成的当前代码运行测试；通过结果只证明当时被测试的代码状态。 |
| “用户显然希望合并。” | 集成方式由用户决定，提供选项并等待答复。 |
| “这个功能已经做完，可以主动提供丢弃选项。” | 标准选项已经完整；只有用户明确要求时才进入丢弃流程。 |
| “用户说删掉就算确认。” | 只有准确输入 `discard` 才能授权删除。 |
| “PR 已创建，Worktree 可以清理了。” | PR 反馈仍需要在该工作区中修改，成果合入前保留 Worktree。 |
| “另一个 Worktree 看起来没用了，顺便清理。” | 只清理本流程负责的 `.worktrees/` 或 `worktrees/` 下的工作区；其他位置由宿主管理。 |
| “删除被拒绝，用 `--force` 就能完成收尾。” | 拒绝意味着存在可能仅保存在该 Worktree 中的文件，强制删除会永久丢失。先列出文件并询问用户。 |
| “合并后的失败大概只是偶发现象。” | 合并结果测试失败时立即停止，保留分支和 Worktree 继续排查。 |
| “基准分支显然是 main。” | 确认分支起点，必要时询问用户；合并到错误分支的恢复成本很高。 |
| “推送被拒绝，强制推送就好。” | 推送被拒绝意味着远端有变化，应先排查；只有用户明确要求时才能强制推送。 |
