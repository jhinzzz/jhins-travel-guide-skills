# jhins-trip-planner

[English / README](./README.md)

这是一个面向 Claude Code 的端到端旅行规划插件仓库，同时也保留了给 Codex 使用的独立 skill 安装方式。

> **2026-04 重命名：**本 skill 原名 `travel-itinerary-redesign`，但「redesign」只是三种输出模式之一，名字覆盖不全当前能力。如果你已安装旧插件，请执行：
>
> ```text
> /plugin uninstall travel-itinerary-redesign@jhins-travel-guide-skills
> /plugin marketplace update jhins-travel-guide-skills
> /plugin install jhins-trip-planner@jhins-travel-guide-skills
> ```
>
> 如果是独立 skill 安装，请从 `~/.claude/skills/` 或 `.claude/skills/` 删除旧的 `travel-itinerary-redesign/` 目录，再安装新的 `jhins-trip-planner/` 目录。

当前仓库已经改成 plugin-first 结构：Claude plugin 就在仓库根目录，真正的 skill 内容在 [`./skills/jhins-trip-planner/`](./skills/jhins-trip-planner/) 下。

## 仓库结构

- [`.claude-plugin/plugin.json`](./.claude-plugin/plugin.json)：Claude plugin manifest
- [`.claude-plugin/marketplace.json`](./.claude-plugin/marketplace.json)：当前仓库自己的 Claude marketplace 清单
- [`skills/jhins-trip-planner/`](./skills/jhins-trip-planner/)：真正的 skill 目录
- [`skills/jhins-trip-planner/SKILL.md`](./skills/jhins-trip-planner/SKILL.md)：主技能文件
- [`skills/jhins-trip-planner/references/intake.md`](./skills/jhins-trip-planner/references/intake.md)：行程需求采集 — 必要输入、提问顺序、最小可用 brief 阈值、主题/节奏/用药/无障碍/儿童/自驾/餐饮三元组采集
- [`skills/jhins-trip-planner/references/trip-prep.md`](./skills/jhins-trip-planner/references/trip-prep.md)：行前准备 — 签证 + 过境签、支付/货币、SIM、保险、当地礼仪、宗教/节庆重叠、多国并行验证
- [`skills/jhins-trip-planner/references/weather-and-output.md`](./skills/jhins-trip-planner/references/weather-and-output.md)：天气感知规划（含气候漂移风险）、输出格式选择
- [`skills/jhins-trip-planner/references/travel-mode.md`](./skills/jhins-trip-planner/references/travel-mode.md)：自由行 vs 跟团决策——何时建议私导/混合插入、持牌运营商甄别
- [`skills/jhins-trip-planner/references/hotel-selection.md`](./skills/jhins-trip-planner/references/hotel-selection.md)：酒店证据标准、分层、渐进式搜索、超时降级与输出规则
- [`skills/jhins-trip-planner/references/transportation.md`](./skills/jhins-trip-planner/references/transportation.md)：往返交通购票时间、到站时间、票价指导、换乘规划与输出格式
- [`skills/jhins-trip-planner/references/local-specialties.md`](./skills/jhins-trip-planner/references/local-specialties.md)：当地手信/特产推荐规则（选品标准、分层、海关/运输约束）
- [`skills/jhins-trip-planner/references/travel-sources.md`](./skills/jhins-trip-planner/references/travel-sources.md)：旅游攻略数据源、交叉验证规则、登录墙兜底（搜索聚合器）与引用格式
- [`skills/jhins-trip-planner/references/knowledge-layers.md`](./skills/jhins-trip-planner/references/knowledge-layers.md)：双层知识模型（Reasoning vs Local Knowledge）、bright-line 判定、按类别降级、目的地匹配框架、搜索建议卡、登录墙穷尽闸
- [`skills/jhins-trip-planner/references/dining-rules.md`](./skills/jhins-trip-planner/references/dining-rules.md)：餐饮规划规则 — 品类矩阵、运营状态核实、目标日期日历、行政区一致性、餐次×品类×区域输入、预订渠道、旺季复查、替换级联
- [`skills/jhins-trip-planner/references/safety-and-emergency.md`](./skills/jhins-trip-planner/references/safety-and-emergency.md)：安全与应急规则 — 目的地紧急号码、医疗就近、领事支持、保险理赔路径、失窃/丢失响应、目的地特定风险
- [`skills/jhins-trip-planner/references/budget.md`](./skills/jhins-trip-planner/references/budget.md)：预算规则 — 按区域 band 分类目占比、隐性成本、refundable 取舍触发、汇率与支付时机
- [`skills/jhins-trip-planner/references/attractions.md`](./skills/jhins-trip-planner/references/attractions.md)：景点规则 — 预约提前期、容量与分时段入场、最晚入场、季节性闭园、每日锚点密度
- [`skills/jhins-trip-planner/references/final-check.md`](./skills/jhins-trip-planner/references/final-check.md)：交付前自检清单（20 条自足断言，按需加载一次，减轻常驻上下文负载）
- [`skills/jhins-trip-planner/assets/trip-data.schema.md`](./skills/jhins-trip-planner/assets/trip-data.schema.md)：HTML 交付物内嵌 `trip` 对象的字段清单
- [`skills/jhins-trip-planner/assets/template.html`](./skills/jhins-trip-planner/assets/template.html)：零依赖响应式单文件 HTML 壳模板，直接解析 `#trip-data` JSON 渲染卡片、Leaflet 地图与 `backups[]` 预置替代预览
- [`skills/jhins-trip-planner/assets/validate.js`](./skills/jhins-trip-planner/assets/validate.js)：该对象的零依赖校验器（`node validate.js <trip.json | page.html>`、`--selftest`、`--gcj02-to-wgs84`）
- [`skills/jhins-trip-planner/agents/openai.yaml`](./skills/jhins-trip-planner/agents/openai.yaml)：内置在 skill 目录内的 OpenAI/Codex 元数据
- [`skills/jhins-trip-planner/references/deep/`](./skills/jhins-trip-planner/references/deep/)：opt-in 深度 reference（`budget` / `dining-rules` / `intake` / `safety-and-emergency` / `trip-prep` 的表格 + 示例扩展）。LLM 只在主 reference 的 pointer 命中 depth trigger 时才读。
- [`evals/jhins-trip-planner/`](./evals/jhins-trip-planner/)：与运行时 skill 包解耦的评测目录 — `test-prompts.json`（41 条回归用例）、`trigger-eval.json`（20 条触发精度用例）、`smoke-eval.json`（6 条低成本发布冒烟包）与自动生成的 [`provenance.md`](./evals/jhins-trip-planner/provenance.md)
- [`scripts/gen-provenance.js`](./scripts/gen-provenance.js)：从 `test-prompts.json` 确定性生成 `evals/*/provenance.md`（支持 `--check` 漂移检测）
- [`scripts/check-provenance.sh`](./scripts/check-provenance.sh)：校验 `test-prompts.json` 里每个 `rule_refs` 锚点真实存在，并验证 `provenance.md` 未漂移
- [`scripts/check-version.sh`](./scripts/check-version.sh)：`VERSION` 必须和 `SKILL.md`（正文 + frontmatter）/ `plugin.json` / `marketplace.json` 对齐
- [`scripts/check-size.sh`](./scripts/check-size.sh)：`SKILL.md` 和 reference 文件必须同时满足行数、字节数与单行长度门禁
- [`scripts/check-all.sh`](./scripts/check-all.sh)：聚合脚本 — 一条命令跑链接、溯源、版本、体积、JSON 语法与 `validate.js`（`--selftest` + `template.html`），已接入 [`.github/workflows/ci.yml`](./.github/workflows/ci.yml)

## Claude Code：通过 marketplace 安装

这个仓库现在已经同时具备：

- Claude plugin
- 自定义 marketplace source

用户可以通过 Claude Code 的 marketplace 机制直接安装，无需等待上架官方 marketplace。

安装命令：

```text
/plugin marketplace add jhinzzz/jhins-travel-guide-skills
/plugin install jhins-trip-planner@jhins-travel-guide-skills
```

对应的非交互 CLI 命令：

```bash
claude plugin marketplace add jhinzzz/jhins-travel-guide-skills
claude plugin install jhins-trip-planner@jhins-travel-guide-skills
```

安装完成后，这个 skill 会通过 plugin 提供给 Claude Code。

> 维护者：本地 plugin 测试、官方 marketplace 提交流程，以及每次发布的检查清单都在 [RELEASING_CN.md](./RELEASING_CN.md)。

## Codex：使用内置 skill installer 安装

OpenAI 的 Codex skills 文档明确写到，`$skill-installer` 可以安装 curated skills，也可以从其他仓库安装 skill。

这意味着 Codex 用户如果愿意用官方推荐流程，就不需要手动下载。

在 Codex 里可以使用类似提示：

```text
Use $skill-installer to install the skill from jhinzzz/jhins-travel-guide-skills, path skills/jhins-trip-planner
```

目前没有单独文档化的 shell 子命令，类似 `codex skill install ...`。当前有文档依据的方式，是在 Codex 中调用 `$skill-installer`。

## Codex：手动安装兜底方案

如果用户不想使用 `$skill-installer`，就手动安装 skill：

1. 将 [`./skills/jhins-trip-planner/`](./skills/jhins-trip-planner/) 复制或软链接到 Codex 的 skill 目录。
2. 确认安装后目录以 `jhins-trip-planner/SKILL.md` 结尾。
3. 如果技能没有自动出现，重启 Codex。

OpenAI 文档当前列出的 Codex skill 路径包括：

- 用户级：`$HOME/.agents/skills/<skill-name>/`
- 仓库级：`.agents/skills/<skill-name>/`

## Claude Code：作为独立 skill 安装

除了 plugin 安装方式，Claude Code 也支持单独安装 raw skill。

如果用户只想安装 skill 本体，不想走 plugin：

1. 将 [`./skills/jhins-trip-planner/`](./skills/jhins-trip-planner/) 复制或软链接到 `~/.claude/skills/jhins-trip-planner/`，供个人使用；或者放到项目内的 `.claude/skills/jhins-trip-planner/`。
2. 确认安装后的目录以 `jhins-trip-planner/SKILL.md` 结尾。
3. 如果当前会话中第一次创建 `.claude/skills/` 顶层目录，重启 Claude Code。

## 用户安装后能做什么

`jhins-trip-planner` 这个 skill 主要用于：

- 从粗略旅行需求开始做行程规划
- 整理碎片化旅行笔记
- 把旅行页面重构成可复用、考虑天气因素的行程指南
- 规划往返交通（航班、高铁、火车、巴士、穿梭巴士、渡轮、的士等），含购票时间、票价区间、建议到站时间、备选方案
- 输出酒店建议，以及贴合路线的餐饮和购物信息
- 推荐当地手信/特产，含证据分级、海关和运输提示

预期输出：

- 仅做规划时：聊天建议或 markdown 大纲，除非明确要求文件
- 做旅行页面或交付物重构时：同时产出 markdown 和 HTML
- 需要单页面时：输出单个 HTML 文件
- 需要可维护项目时：按情况拆分 HTML、CSS、JS

## 版本变动

完整版本记录见 [CHANGELOG.md](./CHANGELOG.md)（中文）· [CHANGELOG_EN.md](./CHANGELOG_EN.md)（English）。

## 参考文档

- Codex skills docs: [developers.openai.com/codex/skills](https://developers.openai.com/codex/skills)
- Claude Code discover/install plugins: [code.claude.com/docs/en/discover-plugins](https://code.claude.com/docs/en/discover-plugins)
- Claude Code create plugins: [code.claude.com/docs/en/plugins](https://code.claude.com/docs/en/plugins)
- Claude Code plugin marketplaces: [code.claude.com/docs/en/plugin-marketplaces](https://code.claude.com/docs/en/plugin-marketplaces)
- Claude Code plugins reference: [code.claude.com/docs/en/plugins-reference](https://code.claude.com/docs/en/plugins-reference)
