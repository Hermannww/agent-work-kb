# 来源索引（Sources Index）

> 本文件记录知识库的全部资料来源、可达性、本地镜像与提取结论。
> 更新时间：2026-12-23（新增 xAI 官方来源）。所有镜像位于 `../sources/`。

## 一、原始 8 个资源链接的可达性

| # | 资源 | 直达官网 | 实际获取方式 | 本地镜像 |
|---|------|----------|--------------|----------|
| 1 | Anthropic courses（提示工程/工具调用/评估等 5 门课） | ❌ 课程页未直达 | `api.github.com` 匿名 API 取 anthropics/courses | `courses__tree.txt` + 4 个 README |
| 2 | Anthropic skills（SKILL.md 技能标准） | ❌ | 同上，anthropics/skills | `skills__tree.txt` + template/skill-creator SKILL.md |
| 3 | OpenAI Swarm（多智能体 handoffs 模式） | ❌ | 同上，openai/swarm README | `openai__swarm__README.md` |
| 4 | OpenAI Agents SDK（Python） | ❌ | 同上，openai/openai-agents-python | `openai__openai-agents-python__README.md` |
| 5 | dair-ai/Prompt-Engineering-Guide | ❌ | 同上 README + techniques 页面 | `dair-ai__Prompt-Engineering-Guide__README.md` + `peg__*.mdx` |
| 6 | Aider（AI 结对编程） | ✅ aider.chat 部分可达 | 同上，Aider-AI/aider + 官网文档镜像 | `Aider-AI__aider__README.md` + `aider__*.md` ×5 |
| 7 | OpenAI Codex CLI | ❌ | 同上，openai/codex + docs/skills + 内置 prompting guide | `codex__*.md` + `codex__tree.txt` |
| 8 | OpenAI Cookbook | ❌ | 同上，openai/openai-cookbook | `cookbook__*.md/txt` + `openai-cookbook__tree.txt` |

### 与目标清单的对应（目标所述 8 个资源）

| 目标资源 | 实际对应来源 | 状态 |
|----------|--------------|------|
| Grok 文档（docs.x.ai） | docs.x.ai 本体不可达（2026-12-22 经 PowerShell 直连、web_fetch、Chrome 浏览器引擎三路径复测均超时）；改由官方 GitHub 仓库覆盖：**xai-org/xai-cookbook**（官方示例库）+ **xai-org/grok-prompts**（官方生产系统提示词），经 `codeload.github.com` 下载 tarball 获取（2026-12-23） | ✅ 内容已覆盖（官方一手来源；站点本体仍不可达） |
| Anthropic 提示工程指南 | anthropics/courses：prompt_engineering_interactive_tutorial + real_world_prompting | ✅ |
| OpenAI 提示工程指南 | openai-cookbook `examples/data/oai_docs/prompt-engineering.txt`（platform.openai.com 指南全文镜像） | ✅ |
| Anthropic 课程 | anthropics/courses（5 门课）+ anthropics/skills（SKILL.md 标准） | ✅ |
| Codex | openai/codex（prompting guide + 示例技能；AGENTS.md/skills/sandbox 三文档为占位页） | ✅（部分占位） |
| OpenAI 多智能体框架 | openai/swarm + openai/openai-agents-python | ✅ |
| DairAI 知识库 | dair-ai/Prompt-Engineering-Guide | ✅ |
| Aider | Aider-AI/aider | ✅ |

**网络结论（重要，供后续会话复用）**：
- 不可达：`docs.x.ai`（2026-12-22 三路径复测仍超时）、`platform.openai.com`（Cloudflare 拦截）、`raw.githubusercontent.com`、`github.com` 主站。
- 可用：`api.github.com` 匿名访问（限流约 60 次/小时/IP），`Accept: application/vnd.github.raw` 头可直接取原始文件。
- **可用（2026-12-23 新发现）：`codeload.github.com`**——直接下载仓库 tarball：`https://codeload.github.com/<org>/<repo>/tar.gz/refs/heads/<branch>`。绕过 github.com 主站封锁，且**不占 API 限流**；整仓一次取全（实测 xai-cookbook 3.9MB 成功）。解压用系统自带 `tar -xzf`。API 限流用尽时的首选通道。
- 本机为 Windows PowerShell 5.1：`Invoke-WebRequest` 的 `.Content` 可能是字节数组，**必须**用 `[System.Text.Encoding]::UTF8.GetString($bytes)` 解码后落盘，否则得到逐行数字的乱码文件。无 `-AsByteStream` 参数（PS7 才有）。

## 二、各来源提取的核心贡献

### 1. anthropics/courses（5 门课的结构与要点）
- **prompt_engineering_interactive_tutorial**：9 章体系 = 基础结构 → 清晰直接 → 角色 → 数据/指令分离 → 输出格式与"替 Claude 说话" → Precognition（逐步思考）→ 示例（few-shot）→ 防幻觉 → 复杂提示词工程；附录：链式提示、工具调用、检索。
- **real_world_prompting**：医疗/通话摘要/客服机器人三个真实案例的提示词构建流程（先写 eval 再迭代是核心思想）。
- **prompt_evaluations**：9 课 = 评估入门 → Workbench 人工评估 → 代码评分 eval → 分类 eval → promptfoo（代码评分/自定义 grader/模型评分）。
- **tool_use**：6 课 = 概览 → 首个工具 → 强制 JSON/结构化输出 → 完整工具调用循环 → tool_choice → 多工具聊天机器人。
- **anthropic_api_fundamentals**：API 基础（消息、流式、错误处理）。

### 2. anthropics/skills（技能打包标准）
- SKILL.md = YAML frontmatter（`name`、`description`）+ Markdown 正文（指令/示例/ guidelines）。
- `skill-creator` 技能教如何把领域知识打包成技能：描述要写清"何时用"、正文保持精简、大文件拆到 references/ 按需加载。
- 生产级示例：docx/pdf/pptx/xlsx 技能（文档处理）、webapp-testing（测试）、mcp-builder、doc-coauthoring。

### 3. openai/swarm（多智能体最小模式）
- 两个原语：**Agent**（instructions + functions）与 **handoff**（返回另一个 Agent 的函数）。
- 执行环：模型补全 → 执行工具 → 切换 Agent → 更新上下文 → 无调用则返回。
- 上下文变量跨 Agent 共享；工具错误作为响应追加回去实现优雅恢复。
- 定位：教学/实验性质，后继为 Agents SDK。

### 4. openai/openai-agents-python（生产级多智能体框架）
- 核心概念：Agents、Handoffs（移交）vs Agents-as-tools（子任务委托）、Tools（函数/MCP/托管）、Guardrails（输入/输出校验）、Human-in-the-loop、Sessions（会话记忆）、Tracing（链路追踪）。
- 设计要点：每个 Agent 窄职责 + 明确指令；移交即上下文转移；护栏先于业务逻辑校验。

### 5. dair-ai/Prompt-Engineering-Guide（技巧分类学）
- 技术清单：zero-shot、few-shot、CoT、self-consistency、ReAct、ReFLExion、prompt chaining、tree-of-thought、knowledge prompting、PAL、RAG、graph prompting、ART、APE、DSP、ActivePrompt 等。
- 应用章节：函数调用、数据生成、代码生成；风险章节：对抗、事实性、偏见。

### 6. Aider（上下文管理与验证闭环的工程实践）
- **repo map**：用 tree-sitter 给全仓库建"关键符号地图"，图排序算法按相关性裁剪到 token 预算（默认 1k）——上下文不是越多越好。
- **conventions 文件**：把编码规范写成 CONVENTIONS.md 只读加载，实测显著改变输出（httpx vs requests 案例）。
- **edit formats**：whole/diff(search-replace)/udiff 等；不同模型适配不同格式；udiff 曾用于抑制 GPT-4 Turbo 的"偷懒省略代码"。
- **lint/test 自动修复环**：每次编辑后跑 lint/test，非零退出码 → 把错误输出喂回 → 自动修复；格式化器要跑两遍避免误报。
- **tips**：只加需要改的文件；目标拆小块一次一步；复杂改动先 `/ask` 讨论计划再动手；卡住就 `/clear` 重来或换模型；新建文件先 `/add`；报错用 `/run` 把输出共享。

### 7. openai/codex（CLI 编码智能体）
- AGENTS.md 约定文件、skills 机制、沙箱执行、slash commands（详见子提取）。
- 内置 openai-docs 示例技能附带完整 prompting guide 参考文档。

### 8. openai/openai-cookbook（官方示例库）
- `prompt-engineering.txt`：OpenAI 官方提示工程指南全文（platform.openai.com 的可达替代）。
- `chatgpt_prompt_guide.md`：ChatGPT 提示指南。
- `evaluation/Building_resilient_prompts_using_an_evaluation_flywheel.md`：评估飞轮——用真实失败案例持续迭代提示词。
- `agents_sdk/multi-agent-portfolio-collaboration/`：多智能体协作的完整提示词实例（PM 基座提示 + 工具重试指令）。
- **tool_retry_prompt.md**（已读全文）：工具调用失败（5xx/4xx/超时/网络）必须重试至多 2 次（共 3 次尝试）；仍失败则在输出中报告并继续其余分析；输入本身无效（如不存在的资源）时不要原样重试。

### 9. xai-org/xai-cookbook + xai-org/grok-prompts（Grok 官方，2026-12-23 补入）

镜像：`xai__cookbook__README.md` + 6 个示例 README（prompt-caching / prompt-injection-defenses / refund-agent-human-approval / reasoning-effort-evals / bug-report-to-fix / database-over-mcp / docs-to-cited-answers）+ `xai__grok-prompts__*` ×5（官方系统提示词）。

- **prompt-caching（上下文管理，量化实测）**：前缀稳定决定缓存命中——系统提示顶部放当前时间使命中率 87%→3%、成本升 2.2–2.9 倍，时间应放最新消息末尾；压缩按输出价计费且压缩后首轮必脱缓存，只在长对话/窗口受限时压；压缩项必须排最前（API 丢弃其前内容），系统提示留在压缩范围外逐字保留（被一起压缩时模型凭手册摘要编造细节）；缓存按 128 token 块；`prompt_cache_key` 提高命中路由；`toInput()` 携带加密推理跨轮续缓存。
- **prompt-injection-defenses（工具调用防护，10 攻击×4 防御实测）**：fence（外部内容当数据，`<untrusted>` 包裹，页面可自闭标签）→ gate（每步最小权限工具）→ validate（参数白名单校验，精确匹配有漏洞需归一化）→ confirm（副作用人环）。单层各有漏网，四层齐开 10/10；裁判（referee）与防御独立实现；攻击非确定（"有一轮没出手"），须多轮套件。
- **refund-agent-human-approval（人环与状态，可恢复模式）**：不可逆操作前停止并落盘续跑状态（响应 ID/调用 ID/参数），凭 `previous_response_id` 跨进程重启恢复同一 run；调用 ID 作幂等键保 exactly-once；审计日志先写后执行（崩溃安全）；计算下沉——政策工具返回政策+已算好的天数/剩余额度，不让模型做日期/累计运算；`parallel_tool_calls:false` 防审批轮悬起多余调用；有界对抗测试（模型扮演生气客户，上限 3 轮，只读公开对话）。
- **reasoning-effort-evals（评估选型）**：代码检查先行，全过的才送模型评审（评审花钱）；评审公平三件套——盲评、成对双向各问一次且一致才判胜、schema 理由先于结论；一份 Zod schema 两用（请求 JSON Schema + 答案校验，畸形输出计错不崩溃）；选型规则=最优容差 5 分内取最便宜、略低分者须省 ≥10% 才胜；30 例下一两例差距是噪声。
- **grok-prompts（官方生产系统提示词）**：`<policy>` 块显式优先级声明（最高优先、系统消息优先于用户消息）；Jinja 条件装配（`{% if chart_tool_enabled %}` 才注入工具指令）；未知事实不编造、显式 redirect 官方 URL；搜索结果须逐条浏览验证（"must use the browse page to verify all points"）；并行搜索取多元视角。
- **bug-report-to-fix（编码代理的安全执行）**：所有命令在仓库全新副本上跑；命令白名单（按 shell 拆词检查、拒管道/重定向/通配符/变量、路径限副本内含符号链接解析）+ 不经 shell + 20s 超时 + 1 万字符输出上限 + 剥离环境变量（API key 对模型不可见）；write_file 只能写副本内；技能渐进披露（frontmatter 常驻、正文按需 cat）；模型停止后 harness 自己重跑测试而不采信其总结；低推理强度会跳过"测试先行"（修复与测试同轮写、测试从未先失败），medium 恢复；压缩阈值 3k 时摘要丢文件名、模型规划编辑不存在的文件——"只在会话长时压缩"；诚实列出防护边界（白名单≠沙箱，重要代码应跑容器/VM）。
- **database-over-mcp（约束由服务器端强制）**：只读由服务器强制而非信任模型——只读连接（SQLite 层拒写）、仅单条 SELECT/WITH（编译首句丢弃其余，挡语句拼接注入）、100 行上限、子进程 5s 超时杀慢查询；`allowed_tools` 白名单（服务器后加的工具未列入即不可达）；每答案一个临时 bearer token（答完即忘）；guard tests 故意发送应被拒的 SQL 验证每条防御真的触发；机械性任务用低推理强度足够（默认强度答案相同但耗时翻倍）；`isError:true` 结果让模型自修 SQL。
- **docs-to-cited-answers（带引用的 RAG）**：schema 引用字段排在答案之前（quotes → 能否回答 → 每条事实带 [n] 引用的答案），引用逐字对照原文机械校验（空白/大小写/弯引号归一化），无有效引用即拒答（"I couldn't find that in your documents"）；元数据过滤器（AIP-160 语法）决定哪些文档计入（同一问题 version=2025/2026 答案不同）；先搜索再把段落交给模型，检索每次确定性可复现、eval 可查排名；eval 20 题含 3 题"无答案"负例（只有说出拒答语才通过）；分块大小贴合文档结构（500 字符/政策一节，而非默认 4k 字节）。

## 三、未取到项的最终状态（2026-12-22 确认）

- Anthropic courses notebook 正文（.ipynb）：未取；课程结构与要点已从 4 个 README 获得，对本库用途足够。需要时可补取。
- Codex `docs/agents_md.md`、`docs/skills.md`、`docs/sandbox.md`：**确认为占位页**——正文仅一行指向 developers.openai.com（不可达）的链接，无实质内容可提取。AGENTS.md/skills/沙箱机制已通过 `codex__prompting_guide.md` 与 `codex__sample_skill_SKILL.md` 间接覆盖。
- GPT-5 prompting guide notebook（`examples/gpt-5/gpt-5_prompting_guide.ipynb`）：未取；内容与 prompt-engineering.txt 大概率重叠，优先级低。