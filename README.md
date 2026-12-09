# agent-workflow-skills

**AI 开发工作流技能库**

可复用的 AI Agent 开发工作流技能，覆盖 Git Worktree 隔离、开发规范、代码审查、分支收尾与构建发布。通用流程与工具、项目适配分开维护；钩子、安装和会话改名功能由各工具分别适配。

## 技能

### branch-thread-title

按 `固定前缀 | 最新任务摘要` 管理会话标题：首次优先使用 Git 分支作为固定前缀，没有分支时使用首次任务摘要；明确切换任务时才更新右侧摘要。闲聊和同一任务的追问不会主动触发改名。

- [技能说明](skills/branch-thread-title/SKILL.md)
- [各工具的支持情况](skills/branch-thread-title/references/platforms.md)
- [Codex 钩子安装说明](skills/branch-thread-title/references/install.md)

当前包含 Codex 专用的自动标题钩子和安装脚本，实际生效依赖宿主支持、信任和模型判断。其他工具目前可复用命名规则，尚未提供自动安装和自动更新适配；请以支持情况说明为准。仅加载技能不会自动安装钩子。

### wechat-miniprogram-release

构建和上传微信小程序，默认连接微信开发者工具，也支持按用户要求使用密钥和 IP 白名单。通用流程与可替换的项目规则分开维护；当前附带 marketingV2 项目规则。

- [技能说明](skills/wechat-miniprogram-release/SKILL.md)
- [marketingV2 项目规则](skills/wechat-miniprogram-release/profiles/default/SKILL.md)
- [微信开发者工具准备与上传](skills/wechat-miniprogram-release/references/devtools.md)
- [密钥上传准备与操作](skills/wechat-miniprogram-release/references/miniprogram-ci.md)

### uni-h5-build

构建 uni-app H5 静态产物，通用构建流程与可替换的项目规则分开维护；当前附带 marketingV2 uni-h5 项目的环境切换规则。

- [技能说明](skills/uni-h5-build/SKILL.md)
- [marketingV2 uni-h5 项目规则](skills/uni-h5-build/profiles/default/SKILL.md)

### marketingv2-development-conventions

用于 marketingV2 前端开发和代码审查，覆盖现有能力复用、历史模块兼容、页面架构、共享业务枚举、字段契约、API 归属，以及 ESLint、安全审计和单元测试的验证顺序。

- [技能说明](skills/marketingv2-development-conventions/SKILL.md)
- [Codex 技能元数据](skills/marketingv2-development-conventions/agents/openai.yaml)

该目录是本技能的维护源；修改后，如需更新已安装的副本，按目标工具的技能安装方式同步整个技能目录。

### using-git-worktrees

开始需要隔离的开发任务时，确认或准备独立工作区；优先复用已有隔离工作区，再使用宿主原生 Worktree 工具，必要时使用 Git Worktree。

- [技能说明](skills/using-git-worktrees/SKILL.md)
- [上游 MIT 许可证](skills/using-git-worktrees/LICENSE)

### finishing-a-development-branch

开发完成并验证通过后，检查分支和工作区状态，引导选择本地合并、推送创建 PR 或保留现状，并按选择完成收尾。

- [技能说明](skills/finishing-a-development-branch/SKILL.md)
- [上游 MIT 许可证](skills/finishing-a-development-branch/LICENSE)

这两个技能收录自 [obra/superpowers](https://github.com/obra/superpowers)，收录日期为 2026-12-04，对应上游提交为 `22f0b463e7a5e579904dd6211a520321035526f7`。两份 `SKILL.md` 基于该上游版本中文化整理，保留原有流程和操作规则；后续维护以本仓库版本为准。各技能目录保留上游 MIT 许可证和 Jesse Vincent 的版权声明。

## 目录结构

```text
skills/
├── branch-thread-title/
│   ├── SKILL.md
│   ├── agents/          # Codex 专用元数据
│   ├── references/      # 各宿主与安装说明
│   └── scripts/         # Codex 专用安装器和钩子
├── using-git-worktrees/
│   ├── SKILL.md
│   └── LICENSE          # 上游许可证
├── finishing-a-development-branch/
│   ├── SKILL.md
│   └── LICENSE          # 上游许可证
├── marketingv2-development-conventions/
├── marketingv2-web-release/
├── uni-h5-build/
└── wechat-miniprogram-release/
```

## 使用

获取仓库：

```bash
git clone https://github.com/mgtx-0910/agent-workflow-skills.git
cd agent-workflow-skills
```

将 `skills/branch-thread-title` 按目标工具的技能安装方式安装或加载。启用 Codex 自动标题时，按照上面的安装说明操作；安装脚本需要 Python 3.10 或以上版本。其他工具请查看其官方技能安装文档和本仓库的支持情况。

使用营销项目开发规约时，将以下三个完整目录一起安装到同一个技能根目录，保持它们互为同级目录，以便规约中的相对引用可以访问依赖技能：

- `skills/marketingv2-development-conventions`
- `skills/using-git-worktrees`
- `skills/finishing-a-development-branch`

仓库中的 Markdown 引用不会自动安装依赖；这两个依赖技能也可以单独安装使用。

本仓库采用 [MIT 许可证](LICENSE)。收录的 Superpowers 技能保留各目录内的上游 MIT 许可证及版权声明。
