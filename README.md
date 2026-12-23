# agent-work-kb — 智能体工作方法知识库

将 OpenAI / Anthropic / xAI 及社区一手资料（Aider、DairAI Prompt Engineering Guide、OpenAI Codex、Swarm/Agents SDK、Anthropic courses 等）提炼成的**可执行工作规则 + 可移植技能库**。纯 Markdown + Anthropic SKILL.md 标准格式，无运行时依赖。

## 目录结构

```
knowledge/
  00_INDEX.md            入口：十大铁律速查（任何代理先读这个）
  01_WORK_RULES.md       总规则手册：§0 总循环 + 六大领域规则
  02_SOURCES.md          来源索引：8 个资源的获取通道、状态与取舍记录
  VERIFICATION_LOG.md    验证记录：每项技能的验证方式与证据链
  skills/                6 个技能（Anthropic SKILL.md 格式，可整体拷走）
    task-planning/       任务拆解：拆成每步可独立验证的小步
    context-management/  上下文管理：最小文件集、稳定前缀、压缩经济账
    prompt-craft/        提示工程：结构模板、证据先行、无证据拒答
    tool-calling/        工具调用：重试分类、错误回灌、四层防御、工具端约束
    multi-agent/         多智能体：并行纪律、编排者不下场、可恢复人环审批
    autonomous-verification/ 自主验证：交付前必查、不信自述、终验重跑
  tools/
    validate_kb.ps1      知识库完整性验证器（36 项检查，退出码 0 = 通过）
sources/                 原始材料镜像（53 个文件，约 1.6MB，仅供人工溯源）
```

## 快速开始

- **代理使用**：接到非平凡任务，先读 `knowledge/00_INDEX.md`，再按任务类型加载对应 `skills/*/SKILL.md`。
- **完整性验证**：`powershell -ExecutionPolicy Bypass -File knowledge\tools\validate_kb.ps1`（需 PowerShell 5.1 或 7）。

## 移植到其他代理

1. **支持 skills 机制的代理**（最省事）：把 `knowledge/skills/` 下 6 个目录整体拷入目标技能目录，如 Claude Code 的 `~/.claude/skills/` 或项目内 `.claude/skills/`、Codex 的 `~/.codex/skills/`。目录名须与 frontmatter `name` 一致（验证器已强制）。
2. **只认约定文件的代理**（AGENTS.md / CLAUDE.md / .cursorrules）：不要整库塞入（污染上下文），写一行入口指针即可：
   > 非平凡任务先读 `<路径>/knowledge/00_INDEX.md`（十大铁律），再按任务类型加载对应 `skills/*/SKILL.md`。
3. **通用/云端代理**：克隆本仓库，首条消息说"先读 knowledge/00_INDEX.md，再读 knowledge/01_WORK_RULES.md"。

## 注意事项

- `sources/` 为公开一手资料的镜像，版权归原作者所有，仅用于溯源；来源清单与许可状态见 `knowledge/02_SOURCES.md`。
- SKILL.md 中「原始出处」引用 `../sources/`，请保持本仓库目录结构完整。
- `knowledge/00_INDEX.md` 含本机绝对路径，换机器/换代理时修改该行。
- 本库采用评估飞轮机制持续演进：每次任务后的失败案例与经验应写回规则并记录到 `VERIFICATION_LOG.md`。