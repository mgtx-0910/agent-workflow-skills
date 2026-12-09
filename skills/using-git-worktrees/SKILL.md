---
name: using-git-worktrees
description: 在开始需要与当前工作区隔离的功能开发或执行实现计划前使用，优先复用已有隔离工作区，其次使用宿主原生工具，最后回退到 Git Worktree。
---

# 使用 Git Worktree

## 概述

确保开发在隔离工作区中进行。优先使用当前平台的原生 Worktree 工具；仅在没有原生工具时，才手动创建 Git Worktree。

**核心原则：** 先检测已有隔离，再使用原生工具，最后回退到 Git。遵循宿主环境的工作区管理方式。

**开始时说明：** “我正在使用 using-git-worktrees 技能准备隔离工作区。”

## 步骤 0：检测已有隔离工作区

**创建任何内容之前，先检查当前是否已经处于隔离工作区。**

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
```

**子模块检查：** Git 子模块中也可能出现 `GIT_DIR != GIT_COMMON`。判断“已处于 Worktree”之前，先确认当前不在子模块中：

```bash
# 如果返回路径，说明当前在子模块中，按普通仓库处理，不据此判定已处于 Worktree
git rev-parse --show-superproject-working-tree 2>/dev/null
```

**如果 `GIT_DIR != GIT_COMMON`，且不在子模块中：** 当前已经是关联 Worktree，直接进入步骤 2（项目准备），不要再创建 Worktree。

根据分支状态报告：

- 命名分支：“已处于隔离工作区 `<path>`，当前分支为 `<name>`。”
- 分离 HEAD：“已处于隔离工作区 `<path>`，当前为分离 HEAD，由外部环境管理；收尾时需要创建分支。”

**如果 `GIT_DIR == GIT_COMMON`，或当前在子模块中：** 按普通仓库检出目录处理。

检查现有指令中是否已明确用户的 Worktree 偏好；尚未明确时，在创建之前询问：

> “是否需要我创建一个隔离 Worktree？这样可以避免开发改动影响当前分支。”

已有明确偏好时直接遵循，不重复询问。用户拒绝创建时，在当前目录开发，直接进入步骤 2。

## 步骤 1：创建隔离工作区

**按以下顺序选择创建方式。**

### 1a：宿主原生 Worktree 工具（优先）

用户已要求使用隔离工作区，或在步骤 0 中同意创建后，检查当前是否提供原生创建方式，例如 `EnterWorktree`、`WorktreeCreate`、`/worktree` 命令或 `--worktree` 参数。有可用方式时使用它，然后进入步骤 2。

原生工具负责目录位置、分支创建及清理。已有原生工具时直接执行 `git worktree add`，可能产生宿主无法识别和管理的工作区状态。

仅在没有可用的原生 Worktree 工具时，才进入步骤 1b。

### 1b：回退到 Git Worktree

**仅当步骤 1a 不适用，即没有可用的原生工具时，才使用 Git 手动创建。**

#### 选择目录

按以下优先级选择；用户明确指定的位置优先于已有目录。

1. **检查指令中是否已指定 Worktree 目录。** 已指定时直接使用，无需再次询问。
2. **检查项目中是否已有 Worktree 目录：**

   ```bash
   ls -d .worktrees 2>/dev/null     # 优先使用，隐藏目录
   ls -d worktrees 2>/dev/null      # 备选目录
   ```

   已有目录时使用它；两者同时存在时，优先 `.worktrees`。
3. **没有其他指引时，** 默认使用项目根目录下的 `.worktrees/`。

#### 安全检查（仅针对项目内目录）

**创建 Worktree 前，必须确认目录已被 Git 忽略：**

```bash
git check-ignore -q .worktrees 2>/dev/null || git check-ignore -q worktrees 2>/dev/null
```

**如果尚未忽略：** 将目录加入 `.gitignore` 并提交该修改，然后继续。

**原因：** 避免将 Worktree 中的整份内容意外提交到仓库。

#### 创建 Worktree

```bash
# 根据选定位置确定路径
path="$LOCATION/$BRANCH_NAME"

git worktree add "$path" -b "$BRANCH_NAME"
cd "$path"
```

**沙箱回退：** 如果 `git worktree add` 因沙箱权限限制而失败，告知用户隔离工作区创建受阻，将在当前目录继续，然后在当前目录执行项目准备及基线测试。

## 步骤 2：项目准备

自动识别并执行适用的准备步骤：

```bash
# Node.js
if [ -f package.json ]; then npm install; fi

# Rust
if [ -f Cargo.toml ]; then cargo build; fi

# Python
if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f pyproject.toml ]; then poetry install; fi

# Go
if [ -f go.mod ]; then go mod download; fi
```

## 步骤 3：验证基线

运行测试，确认工作区的初始状态：

```bash
# 使用适合当前项目的命令
npm test / cargo test / pytest / go test ./...
```

**测试失败时：** 报告失败项，询问用户继续开发还是先排查。

**测试通过时：** 报告已准备就绪。

### 汇报示例

```text
Worktree 已就绪：<full-path>
测试通过（<N> 项，0 失败）
可以开始实现 <feature-name>
```

## 速查表

| 情况 | 处理方式 |
|------|----------|
| 已在关联 Worktree 中 | 跳过创建（步骤 0） |
| 当前在子模块中 | 按普通仓库处理（步骤 0 的子模块检查） |
| 有原生 Worktree 工具 | 使用原生工具（步骤 1a） |
| 没有原生工具 | 回退到 Git Worktree（步骤 1b） |
| 已有 `.worktrees/` | 使用该目录，并确认已忽略 |
| 已有 `worktrees/` | 使用该目录，并确认已忽略 |
| 两个目录都存在 | 使用 `.worktrees/` |
| 两个目录都不存在 | 检查指令文件，没有其他指引时使用 `.worktrees/` |
| 目录尚未忽略 | 加入 `.gitignore` 并提交 |
| 创建时出现沙箱权限错误 | 告知用户并回退到当前目录 |
| 基线测试失败 | 报告失败并询问 |
| 没有 `package.json` / `Cargo.toml` | 跳过相应的依赖安装 |

## 常见误区

| 说法 | 应遵循的规则 |
|------|--------------|
| “明显不在 Worktree 中，不用检查。” | 执行步骤 0。宿主创建的隔离工作区和子模块都可能误导判断，应以检测结果为准。 |
| “直接执行 `git worktree add` 比找原生工具更快。” | 原生工具（如 `EnterWorktree`）负责目录、分支及清理；绕过它可能产生宿主无法识别和管理的状态。 |
| “Worktree 目录应该已经被忽略了。” | 执行 `git check-ignore`；未忽略的目录可能导致整份 Worktree 内容被提交。 |
| “目录名随便选就行。” | 明确指令优先，其次是项目已有目录，最后才是默认 `.worktrees/`。 |
| “新工作区可以晚点再做基线测试。” | 基线不明确会使后续失败难以归因。先运行测试；失败后是否继续由用户决定。 |
