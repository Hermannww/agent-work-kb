---
name: prompt-craft
description: 提示词工程技能——撰写与优化任何提示词：系统提示、子代理任务指令、技能 description、面向用户的模板。适用于：需要写一段指令让模型/子代理可靠执行时，或现有提示词效果不佳需要迭代时。
---

# 提示词工程（Prompt Craft）

来源：OpenAI 官方提示工程指南、ChatGPT 提示指南、Codex prompting guide、Anthropic 提示教程、dair-ai 指南、skill-creator、xAI 官方生产系统提示词。

## 何时使用
- 写系统提示、子代理 prompt、技能文件 description
- 现有提示输出不稳定、太泛、跑题
- 需要结构化输出（JSON/表格/特定格式）
- 需求模糊，需要先澄清再动笔

## 核心规则
1. **实习生交接心智模型**：把提示当交给新实习生的交接文档——背景（他是谁、为谁做）、任务（做什么）、"好"的标准（验收）。求清晰不求 clever。
2. **结构模板**：
   ```
   # Context        —— 背景 + 角色（persona）
   # Instructions   —— 具体步骤/要求，用分隔符包住数据
   # Constraints    —— 目标受众、格式、覆盖范围、不可协商约束、验收标准
   ```
3. **越少猜越好**：给细节、指定角色、写明步骤、给示例（few-shot 常常一个高质量示例就够）、限定输出长度与格式。
4. **单一交付物**：一个提示只要求一个交付物；任务越多每项越薄。
5. **给思考空间**：复杂任务允许/要求中间推理（"先独立解一遍再对比"、"逐步思考"）；不要让模型跳过分析直接给结论。
6. **防幻觉三件套**：基于参考文本回答 + 给引文；不确定处标 "(needs verification)"；收尾前自列所做假设。
7. **元提示澄清**：需求不清时先让模型提问、复述意图、找缺口，再把回答整理成干净提示。注意：缺源材料或需求本身无解时不适用。
8. **风格显式化**：指定散文/列表/表格偏好；需要时给填充词黑名单（delve、leverage、"Bottom Line"、"In conclusion" 等）。
9. **解释 why**：每条要求讲原因，代替堆 MUST/NEVER；全大写命令是黄旗，说明你没想清楚 why。
10. **description 写法**（技能/工具触发用）：写"做什么 + 何时用"，措辞略 pushy 防漏触发；触发条件全部放 description，不放正文；用 20 条真实触发/不触发查询测试（负面用例要 near-miss 而非明显无关），按测试分数选描述，60/40 划分防过拟合。
11. **行动偏向**：提示中要求对方"坚持到目标完成"，不要停在"是的我可以"或只提方案。
12. **显式优先级层级**（xAI 官方 Grok 系统提示做法）：多组约束并存时声明它们的优先关系（"\<policy\> 块取最高优先级；系统消息优先于用户消息"），冲突时模型不必猜。
13. **条件装配**：按实际可用的工具/场景条件化组装提示——工具未启用就不注入它的说明（xAI 官方模板用 Jinja `{% if chart_tool_enabled %}` 包裹图表指令）。写子代理提示同理：不给它装用不上的指令。
14. **未知事实显式转向**：对不掌握的事实（价格、配额、时效信息），"不编造、转向权威来源"优于猜测（xAI 官方提示：订阅价格一律 redirect 到官方 URL，"Do not make up any information on your own"）。与规则 6 防幻觉三件套互补：引文管"有参考"，转向管"无参考"。
15. **证据先行 + 机械校验 + 拒答**（xAI docs-to-cited-answers）：需要引用的输出，schema 里把"证据引用"字段放在"结论"字段之前（quotes → 能否回答 → 每条事实后带 [n] 引用的答案），让模型先挑证据再写结论；引用逐字对照原文段落机械校验（空白/大小写/弯引号归一化）；无有效引用就拒答（"I couldn't find that in your documents"）而不是硬答。与自主验证的"理由先于结论"同原理：证据在前，结论在后。评估集要含"无答案"负例（该例 20 题中 3 题只有说出拒答语才算过）。

## 迭代流程（提示词不达标时）
1. 收集 3-5 个真实失败例（不要凭空想象）。
2. 开放编码：逐条写失败原因 → 归并成失败类别 → 量化占比。
3. 针对占比最高的类别改提示（一次只改一类，便于归因）。
4. 用同一组失败例 + 新增例子回归测试。
5. 记录：什么改动解决了什么类别（写入 VERIFICATION_LOG 或技能出处）。

## 检查清单
- [ ] "好"的标准能用一两句话说出吗？
- [ ] Context / Instructions / Constraints 分节了吗？数据用分隔符包住了吗？
- [ ] 只有一个交付物吗？
- [ ] 需要判断的地方给了思考空间吗？
- [ ] 事实性要求有引文/标注机制吗？
- [ ] 每条规则能解释 why 吗？

## 反模式
- 堆砌 MUST/NEVER 而不解释原因
- 一个提示塞五个任务
- 用"写得更好些"这类模糊指令代替具体标准
- 凭感觉改提示词，不做失败例分析（prompt-and-pray）
- description 写得太含蓄导致技能/工具从不被触发

## 原始出处
`sources/cookbook__openai_prompt_engineering.txt`、`cookbook__chatgpt_prompt_guide.md`、`codex__prompting_guide.md`、`anthropic_skills__skill_creator_SKILL.md`、`courses__pe_tutorial_README.md`、`peg__cot.mdx`、`xai__grok-prompts__grok4p1_thinking_system_prompt.j2.txt`（规则 12/13）、`xai__grok-prompts__ask_grok_system_prompt.j2.txt`（规则 14、搜索验证要求）、`xai__cookbook__docs-to-cited-answers_README.md`（规则 15）。