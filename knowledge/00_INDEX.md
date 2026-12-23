# 智能体工作方法知识库（Agent Work Playbook）

> **这是什么**：从 OpenAI / Anthropic / 社区 8 个一手来源（Anthropic courses、Anthropic skills、OpenAI Swarm、OpenAI Agents SDK、dair-ai 提示工程指南、Aider、OpenAI Codex、OpenAI Cookbook）中提取、验证并整理成的 AI 智能体工作方法库。
> **为谁写**：未来的我（及任何接手的智能体）。接到任务时先读这里，再按需加载对应技能。
> **位置**：`C:\Users\Administrator\Documents\Strata\Workspace\knowledge\`

## 文件地图

| 文件 | 内容 | 何时读 |
|------|------|--------|
| `00_INDEX.md`（本文件） | 入口与十大铁律 | 每次新任务开始时 |
| `01_WORK_RULES.md` | 工作规则手册：总循环 + 六大领域规则细则 | 执行复杂/多步任务前 |
| `02_SOURCES.md` | 来源索引：8 个资源的可达性、本地镜像、提取结论、网络经验 | 需要溯源或补充阅读时 |
| `VERIFICATION_LOG.md` | 真实任务验证记录与纠错日志 | 了解方法是否被验证过、有何失效记录 |
| `tools/validate_kb.ps1` | 知识库格式自动验证器（6 项检查；退出码 0 = 全过） | 每次改动本知识库后（见 §8 S6） |
| `skills/task-planning/SKILL.md` | 任务拆解与规划技能 | 任务 ≥3 步或不确定时 |
| `skills/context-management/SKILL.md` | 上下文管理技能 | 读代码/长会话/多文件时 |
| `skills/prompt-craft/SKILL.md` | 提示词工程技能（写提示词、系统提示、给子代理下指令） | 需要写/优化任何提示词时 |
| `skills/tool-calling/SKILL.md` | 工具调用技能（重试、错误处理、结构化输出） | 调用 API/工具/子代理时 |
| `skills/multi-agent/SKILL.md` | 多智能体协作技能（handoff vs 委托、护栏、人在环） | 使用子代理/多角色协作时 |
| `skills/autonomous-verification/SKILL.md` | 自主验证技能（评估飞轮、代码评分、自我纠错环） | 每次产出交付物前后 |

原始资料镜像在 `../sources/`（文件名以来源仓库命名）。

## 十大铁律（速查版）

1. **先明确验收标准再动手**——把"做完"定义成可检查的条件（eval 先行）。
2. **小步拆解**——每步可独立验证；一次只做一步，做完验证再做下一步。
3. **上下文按需加载**——只读与当前步骤相关的文件；规范/约定文件只读加载；无关内容会污染判断。
4. **给模型看真实证据**——报错输出、测试失败、lint 结果原样喂回，不要凭记忆猜错误。
5. **工具失败重试至多 3 次**——5xx/超时/网络错误重试同样输入；输入本身无效（4xx 资源不存在）换输入或放弃并报告。
6. **每次产出必验证**——能跑就跑（脚本/测试/编译器），不能跑就用代码评分规则或模型评审检查；验证结果写下来。
7. **失败要回灌**——验证失败不是终点：分析根因 → 修正 → 重新验证，并把失败案例记入飞轮（下次提示词/规则要覆盖它）。
8. **复杂改动先出计划**——计划先行（讨论/评审），批准后再执行；执行中偏离计划要显式说明。
9. **卡住就重置**——连续 2 次同方向失败：换方法/换角色/清空上下文重来，不要死磕。
10. **每次任务后沉淀**——新学到的坑和有效做法写回本知识库（更新对应文件 + 长期记忆）。

## 使用方式

- 新会话：`memory_recall` 搜 "agent work playbook" 或读本文件 → 按任务类型加载对应 SKILL.md。
- 技能文件遵循 Anthropic SKILL.md 标准（YAML frontmatter：name + description；description 必须写清"何时使用"）。
- 本库本身也是持续迭代对象：每次纠错后更新对应文件并在 `VERIFICATION_LOG.md` 记录。
- **改动本库后必须运行 `pwsh -NoProfile -File knowledge\tools\validate_kb.ps1`，确认全部通过（退出码 0）再交付**（见 01_WORK_RULES §8 S6；回归靠脚本，不靠目检）。

## 技能文件规范（新增技能必须遵守）

- 位置 `skills/<技能名>/SKILL.md`；`<技能名>` 用 kebab-case，且与 frontmatter 的 `name` 逐字符一致（验证器检查 3 强制）。
- YAML frontmatter 必含非空 `name` 与 `description`。description 写清"做什么 + 何时用"，措辞略 pushy 以防漏触发；触发条件全部放 description，不放正文（skill-creator 原则）。
- 正文必含五个章节，名称逐字统一（验证器检查 4 强制）：`## 何时使用`、`## 核心规则`、`## 检查清单`、`## 反模式`、`## 原始出处`；建议在核心规则之后加 `## 步骤`（编号的操作步骤）。
- `## 原始出处` 列出支撑该技能的 `../sources/` 镜像文件路径，保证可溯源。