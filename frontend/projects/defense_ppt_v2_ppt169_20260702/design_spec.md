# 运输方案比价与优化智能体 — 答辩 PPT v2 — Design Spec

> Human-readable design narrative. Machine-readable execution contract: `spec_lock.md`.

## I. Project Information

| Item | Value |
| ---- | ----- |
| **Project Name** | 运输方案比价与优化智能体 答辩 PPT v2 |
| **Canvas Format** | PPT 16:9 (1280×720) |
| **Page Count** | 19 |
| **Design Style** | dark-tech — 继承原答辩 PPT 深蓝科技风 |
| **Target Audience** | 软件学院实训课程答辩评审老师 |
| **Use Case** | 10–12 分钟答辩演示，提前拷至教室电脑 |
| **Created Date** | 2026-07-02 |

---

## II. Canvas Specification

| Property | Value |
| -------- | ----- |
| **Format** | PPT 16:9 |
| **Dimensions** | 1280×720 |
| **viewBox** | `0 0 1280 720` |
| **Margins** | left/right 60px, top 50px, bottom 40px |
| **Content Area** | 1160×630 (safe area) |

---

## III. Visual Theme

### Theme Style

- **Mode**: `showcase` — 视觉主导，每页一个核心信息，少字多图
- **Visual style**: `dark-tech` — 深色画布、发光强调、几何精密
- **Theme**: Dark theme
- **Tone**: 专业、科技、自信、工程化

### Color Scheme

> 继承原答辩 PPT 深蓝科技色调，适配 dark-tech 风格。

| Role | HEX | Purpose |
| ---- | --- | ------- |
| **Background** | `#0A1628` | 页面背景（深海军蓝） |
| **Secondary bg** | `#112240` | 卡片背景、区块背景 |
| **Surface** | `#1A3050` | 面板提升层、代码块背景 |
| **Primary** | `#2563EB` | 标题装饰、关键区块、图标主色 |
| **Accent** | `#0FB5BA` | 数据高亮、关键信息、强调数字 |
| **Secondary accent** | `#6366F1` | 次级强调、渐变过渡 |
| **Body text** | `#E2E8F0` | 正文（浅灰白） |
| **Secondary text** | `#94A3B8` | 说明文字、标注 |
| **Tertiary text** | `#64748B` | 补充信息、页脚 |
| **Border/divider** | `#1E3A5F` | 卡片边框、分割线 |
| **Success** | `#22C55E` | 正向指标（绿） |
| **Warning** | `#F59E0B` | 注意标记（琥珀） |
| **Grid** | `#1A3050` | 背景网格线（极淡） |

### Gradient Scheme

```xml
<!-- 页面顶部氛围光 -->
<radialGradient id="topGlow" cx="50%" cy="0%" r="60%">
  <stop offset="0%" stop-color="#2563EB" stop-opacity="0.12"/>
  <stop offset="100%" stop-color="#0A1628" stop-opacity="0"/>
</radialGradient>

<!-- 底部渐变条（封面/章节页使用） -->
<linearGradient id="bottomBar" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0%" stop-color="#0A1628" stop-opacity="0"/>
  <stop offset="100%" stop-color="#0A1628" stop-opacity="0.95"/>
</linearGradient>
```

---

## IV. Typography System

### Font Plan

**Typography direction**: 现代 CJK 无衬线 + 等宽代码，黑体标题有力、微软雅黑正文清晰。

| Role | Chinese | English | Fallback tail |
| ---- | ------- | ------- | ------------- |
| **Title** | `SimHei, "Microsoft YaHei"` | `"Segoe UI", Arial` | `sans-serif` |
| **Body** | `"Microsoft YaHei", "PingFang SC"` | `Arial, "Segoe UI"` | `sans-serif` |
| **Emphasis** | — | `Georgia` | `serif` |
| **Code** | — | `Consolas, "Courier New"` | `monospace` |

**Per-role font stacks**:
- Title: `SimHei, "Microsoft YaHei", "PingFang SC", "Segoe UI", Arial, sans-serif`
- Body: `"Microsoft YaHei", "PingFang SC", Arial, "Segoe UI", sans-serif`
- Emphasis: `Georgia, "Times New Roman", serif`
- Code: `Consolas, "Courier New", monospace`

### Font Size Hierarchy

**Baseline**: Body font size = 20px（适中密度，适合答辩投影）

| Purpose | Ratio to body | Px range | Weight |
| ------- | ------------- | -------- | ------ |
| Cover title (hero headline) | 2.5–4x | 50–80px | Bold |
| Chapter / section opener | 2–2.5x | 40–50px | Bold |
| Page title | 1.5–2x | 30–40px | Bold |
| Hero number (KPI) | 1.8–2.5x | 36–50px | Bold |
| Subtitle | 1.2–1.5x | 24–30px | SemiBold |
| **Body content** | **1x** | **20px** | Regular |
| Annotation / caption | 0.7–0.85x | 14–17px | Regular |
| Page number / footnote | 0.5–0.65x | 10–13px | Regular |

### Formula Rendering Policy

`text-only` — 本项目公式简单（`Cost = max(Min_Cost, Rate × Weight)`），直接在 SVG 中用等宽字体渲染，无需 LaTeX 渲染。

---

## V. Layout Principles

### Page Structure

- **Header area**: 顶部 50px 起始，标题 + 英文副标题 + 左侧强调色短线装饰
- **Content area**: y=110 至 y=660，根据页面密度自适应
- **Footer area**: 底部 40px，页码（格式 `XX / 19`）+ 项目简称

### Layout Pattern Library

| Pattern | Suitable Scenarios |
| ------- | ----------------- |
| **Single column centered** | 封面、致谢、关键结论 |
| **Asymmetric split (3:7)** | 图表+解读、痛点+方案对比 |
| **Top-bottom split** | 架构图+说明、流程图+详解 |
| **Three/four column cards** | 团队分工、创新点罗列、功能特性 |
| **Z-pattern / waterfall** | 项目迭代时间线、难点→解决→效果 |
| **Full-bleed + floating text** | 章节封面页、演示截图页 |
| **Negative-space-driven** | KPI 大字报、核心数据展示 |

### Spacing

| Element | Value |
| ------- | ----- |
| Safe margin | 60px |
| Content block gap | 28px |
| Card gap | 24px |
| Card padding | 24px |
| Card border radius | 8px |
| Icon-text gap | 12px |

---

## VI. Icon Usage Specification

### Source

- **Built-in icon library**: `tabler-outline`（描边风格，轻盈专业，适配 dark-tech）
- **Stroke width**: 2px（deck-wide）

### Recommended Icon List

| Purpose | Icon Path | Page |
| ------- | --------- | ---- |
| 行业痛点 | `tabler-outline/alert-triangle` | P03 |
| 目标 | `tabler-outline/target` | P04 |
| 需求 | `tabler-outline/clipboard-list` | P05 |
| 方案 | `tabler-outline/bulb` | P06 |
| 架构 | `tabler-outline/layers-linked` | P07 |
| AI 引擎 | `tabler-outline/brain` | P08 |
| 比价算法 | `tabler-outline/calculator` | P09 |
| 转运路由 | `tabler-outline/route` | P10 |
| 代码 | `tabler-outline/code` | P11 |
| 演示 | `tabler-outline/device-laptop` | P12 |
| 测试 | `tabler-outline/checklist` | P13 |
| 团队 | `tabler-outline/users` | P14 |
| 难点 | `tabler-outline/mountain` | P15 |
| 创新 | `tabler-outline/sparkles` | P16 |
| 收获 | `tabler-outline/books` | P17 |
| 改进 | `tabler-outline/arrow-forward-up` | P18 |
| 致谢 | `tabler-outline/heart` | P19 |

---

## VII. Visualization Reference List

Catalog read: 71 templates

| Page | Template | Path | Summary-quote (verbatim) | Usage |
| ---- | -------- | ---- | ------------------------ | ----- |
| P07 | layered_architecture_diagram | `templates/charts/layered_architecture_diagram.svg` | "Pick for four-to-six-layer technology stacks (frontend→backend→AI→data). Skip if the architecture has only 2-3 tiers (use vertical_pillars)." | 五层架构图：前端→API→智能体→业务→数据 |
| P09 | process_flow | `templates/charts/process_flow.svg` | "Pick for 4-7 sequential steps with a clear input-to-output direction. Skip if the flow has branching or conditional paths (use decision_tree)." | 比价流程：输入→匹配→计费→过滤→排序→推荐 |
| P14 | team_roster_cards | `templates/charts/team_roster_cards.svg` | "Pick for 3-6 team members shown as profile cards (photo + name + role + contribution). Skip for org-chart hierarchy (use hierarchy_tree)." | 四人团队分工卡片 |
| P15 | challenge_solution_pairs | `templates/charts/challenge_solution_pairs.svg` | "Pick for 2-4 paired challenge→solution items, each with a short problem statement and its resolution. Skip if challenges don't have clear solutions." | 四大难点→解决→效果三联 |

**Runners-up considered**:
- `vertical_pillars` | rejected for P07: 五层架构用分层图更直观，pillars 适合并列关系而非层次关系
- `numbered_steps` | rejected for P09: 比价流程有明确的输入→输出方向，process_flow 更合适
- `pie_chart` | rejected for P14: 分工页是人员卡片而非比例数据

---

## VIII. Image Resource List

> 用户提供所有图片。以下为 placeholder 标注，SVG 中用虚线框 + 标签标明放什么图片。

| Filename | Dimensions | Ratio | Purpose | Type | Layout pattern | Acquire Via | Status | Reference |
| -------- | --------- | ----- | ------- | ---- | -------------- | ----------- | ------ | --------- |
| demo_main_ui.png | 1280×720 | 1.78 | 系统主界面完整截图（工作台状态，含 TopBar + QueryComposer + 结果区） | Screenshot | #38 full-bleed screenshot + #29 two-stop scrim | user | Placeholder | 系统主界面截图：展示完整工作台，含顶部状态栏、查询输入区、比价结果列表 |
| demo_agent_chat.png | 1280×720 | 1.78 | AI 智能体对话界面截图（自然语言输入 + 解析结果 + 推荐回复） | Screenshot | #38 full-bleed screenshot + #29 two-stop scrim | user | Placeholder | Agent 对话截图：展示自然语言输入 → 意图识别 → 方案推荐完整链路 |
| test_results.png | ~900×500 | ~1.8 | 测试结果汇总图表（评测指标表格/柱状图） | Chart | #2 left-third text + right image | user | Placeholder | 测试结果截图：展示方案匹配准确率 100%、运费计算准确率 100%、NL 解析准确率 92.9% 等核心指标 |
| architecture_diagram.png | ~1000×500 | ~2.0 | 系统架构图（五层架构示意） | Diagram | #8 top-bottom split (diagram top, labels bottom) | user | Placeholder | 系统五层架构图：前端层→API层→智能体层→业务层→数据层，各层标注技术栈 |

---

## IX. Content Outline

### Part 1: 开篇 (P01–P02)

#### P01 — 封面

- **Layout**: Full-bleed dark background + centered title stack
- **Rhythm**: `breathing`
- **Title**: 基于大模型的运输方案比价与优化智能体
- **Subtitle**: Freight Comparison and Optimization Agent
- **Info**: 华南理工大学软件学院 · 团队 PeppaPigFamily | 邱卓昕 · 江梓杰 · 江皓然 · 沈飞扬 | 指导教师：郭芬、杜卿 · SCUT 2026
- **Content**: 深色背景 + 顶部氛围光 + 底部渐变条，标题居中大字（60px SimHei），英文副标题 24px，底部团队信息 14px 次级文字

#### P02 — 汇报目录

- **Layout**: Asymmetric two-column — 左 40% 目录标题，右 60% 四章节卡片
- **Rhythm**: `anchor`
- **Title**: 汇报目录 · CONTENTS
- **Core message**: 从 WHY 到 WHAT 到 HOW 到 RESULT，用数据和代码闭环论证。
- **Content**:
  - 01 WHY — 行业痛点与实训目标 · 报价分散、组合复杂、结构化门槛高
  - 02 WHAT — 总体方案与系统架构 · Vue + FastAPI + LLM 五层架构
  - 03 HOW — 核心模块与关键算法 · LLMService / FreightService / GraphRouter
  - 04 RESULT — 测试成果、团队分工与收获 · 用数据、截图和 BadCase 闭环

---

### Part 2: 选题背景与需求 (P03–P05)

#### P03 — 项目背景与行业痛点

- **Layout**: Asymmetric split — 左 50% 传统流程 vs 右 50% 本系统流程
- **Rhythm**: `dense`
- **Title**: 项目背景与行业痛点 · WHY WE BUILT IT
- **Core message**: 传统人工比价流程繁琐低效，报价分散、组合复杂、输入门槛高、推荐缺少解释——AI 智能体可以系统性解决这四个痛点。
- **Visualization**: —
- **Content**:
  - **左侧 — 传统人工流程**: ① 收集多份报价表 → ② 按港口、重量、时效手工筛选 → ③ 逐项计算费用并比较 → ④ 人工解释为什么推荐 → ⑤ 数据更新后重新比一遍
  - **右侧 — 本系统流程**: ① 自然语言或表单输入需求 → ② AI 字段抽取与缺失追问 → ③ 自动匹配承运商报价 → ④ 费用、时效、服务综合评分 → ⑤ 推荐理由与报告一键导出
  - **底部痛点标签**: 报价表分散 | 组合条件复杂 | 输入门槛较高 | 推荐缺少解释

#### P04 — 实训目标

- **Layout**: Three-column cards — 知识目标 / 技能目标 / 工程目标
- **Rhythm**: `anchor`
- **Title**: 实训目标 · TRAINING OBJECTIVES
- **Core message**: 通过 6 周实训，系统掌握"需求分析→架构设计→AI 集成→工程交付"的完整软件开发流程。
- **Visualization**: —
- **Content**:
  - **知识目标**: 掌握 FastAPI + Vue 全栈架构设计；理解 LLM Agent 工具调用与多轮槽位补全机制；熟悉物流行业计费规则与费率表数据结构
  - **技能目标**: 能够独立完成从需求文档到可运行系统的全流程开发；掌握 AI 赋能软件系统的工程化方法（提示词设计、CoT、规则引擎兜底）；具备分层测试与 BadCase 回归分析能力
  - **工程目标**: 交付一键启动、开箱即用的演示系统（setup.bat → run.py）；产出规范的软件文档（需求说明书、基线评测报告、测试报告、优化报告）

#### P05 — 需求分析概览

- **Layout**: Four-quadrant 2×2 grid — 功能需求 / 非功能需求 / 数据需求 / 接口需求
- **Rhythm**: `dense`
- **Title**: 需求分析概览 · REQUIREMENTS OVERVIEW
- **Core message**: 四大类需求覆盖功能、性能、数据、接口，形成完整的需求基准，指导 6 周迭代开发。
- **Visualization**: —
- **Content**:
  - **FR — 功能需求**: FR1 订单信息录入（表单 + NL 双入口）/ FR2 承运商方案匹配（港口 + 重量区间）/ FR3 运输成本计算 Cost = max(Min, Rate × Weight) / FR4 最优方案推荐（时效过滤 + 成本排序）
  - **NFR — 非功能需求**: 性能 ≤5s 响应 / 可用性 界面友好、一键导出 / 准确性 100% 计费正确 / 安全性 本地处理
  - **数据需求**: FreightRates.csv 1,540 条基础数据 → 扩展至 9,556 条运行态数据 / 覆盖 14 家承运商、10 个起运港、8 个目的港
  - **接口需求**: /api/compare 结构化比价 / /api/agentic_chat AI 智能对话 / /api/ports 港口查询 / /api/statistics 数据统计 / /api/export 报告导出

---

### Part 3: 总体方案与架构 (P06–P07)

#### P06 — 总体方案设计

- **Layout**: Five-step horizontal flow (顶部) + 下方详细说明卡片
- **Rhythm**: `dense`
- **Title**: 总体方案：从需求输入到方案推荐 · SOLUTION OVERVIEW
- **Core message**: 五步流水线——输入需求 → AI 解析 → 匹配报价 → 计算评分 → 推荐与解释，形成闭环智能体。
- **Visualization**: —
- **Content**:
  - **Step 1 输入需求**: 自然语言（"100kg 从大连到厦门，越快越好"）或结构化表单，双入口降低使用门槛
  - **Step 2 AI 解析**: LLM 意图识别 + 字段抽取 + 缺失槽位追问；正则快速路径兜底（<50ms），LLM 失败时自动 fallback
  - **Step 3 匹配报价**: Pandas 向量化筛选（Orig_Port + Dest_Port + 重量区间），万级数据亚秒级响应
  - **Step 4 计算评分**: Cost = max(Min_Cost, Rate × Weight)，三维加权评分（成本 × 时效 × 服务评级），支持 cost/time/balanced 三种优先级
  - **Step 5 推荐与解释**: 最优方案高亮 + 推荐理由（LLM 生成 or 模板兜底）+ 转运备选 + 报告导出（TXT + DOCX）

#### P07 — 系统五层架构

- **Layout**: Top-bottom split — 上方架构图（占 60%），下方各层说明（占 40%）
- **Rhythm**: `dense`
- **Title**: 分层系统架构 · SYSTEM ARCHITECTURE
- **Core message**: Vue 3 → FastAPI → LLMService/ToolManager → FreightService/GraphRouter → SQLite/CSV，五层解耦、各层可独立测试。
- **Visualization**: `layered_architecture_diagram`
- **Content**:
  - **前端层 — Vue 3 + Element Plus + Vite**: CompareForm / QueryComposer / ResultTable / ChatPanel / HistoryPanel / AssistantBubble；响应式布局、深浅色主题
  - **API 层 — FastAPI + Uvicorn**: /api/compare · /api/agentic_chat · /api/chat · /api/ports · /api/statistics · /api/data_preview · /api/export；CORS 全开放、支持用户自定义 LLM 凭证
  - **智能体层 — LLMService + ToolManager + Agentic Chat**: 意图识别、字段抽取、多轮槽位补全、工具调用；6 个注册工具（compare_freight / get_ports / get_statistics / export_report / explain_cost / compare_carriers）
  - **业务层 — FreightService + GraphRouter**: 区间匹配、运费计算 Cost = max(Min_Cost, Rate × Weight)、三维加权评分、BFS/DFS 转运路由搜索、次优/Fallback 推荐
  - **数据层 — SQLite + CSV 双模式**: 9,556 条运行态报价记录，支持 CSV/Excel 上传更新；DBDataStore 与 CSVDataStore 实现同一 BaseDataStore 抽象接口

---

### Part 4: 核心模块详细设计 (P08–P11)

#### P08 — 核心模块：AI 智能体引擎

- **Layout**: Z-pattern — 左上标题，右上代码块，左下流程图，右下关键设计决策
- **Rhythm**: `dense`
- **Title**: AI 智能体引擎 · LLMSERVICE + TOOLMANAGER
- **Core message**: 三层解析策略（正则快速路径 → LLM 深度解析 → 静态规则 fallback）+ 工具调用框架，保证准确率和可用性的平衡。
- **Visualization**: —
- **Content**:
  - **三层解析策略**: ① 正则快速路径 <50ms — 覆盖 80% 标准输入（"100kg PORT08→PORT09"）；② LLM 深度解析 ~7s — 处理口语化表达、中文港口名、模糊时效（"越快越好"→ priority=time）；③ 静态规则 fallback — LLM 不可用/API 错误时自动降级，系统不中断
  - **多轮槽位补全**: 信息不完整时主动追问（"还需要补充：起运港、目的港"）；Session 管理支持上下文记忆；代码级 followup 解析避免 LLM 二次调用
  - **6 个 Agent 工具**: compare_freight（比价）/ get_ports（港口列表）/ get_statistics（数据统计）/ export_report（导出报告）/ explain_cost（费用说明）/ compare_carriers（承运商对比）；每工具 = ToolDefinition(name + description + JSON Schema parameters + async function)
  - **关键设计决策**: temperature=0.1 保证输出稳定；JSON 格式约束 + Markdown 兼容处理；_validate_ports() 第二道防线逐字段校验纠正

#### P09 — 核心模块：比价与推荐算法

- **Layout**: Top-bottom split — 上方流程图，下方关键公式 + 代码片段
- **Rhythm**: `dense`
- **Title**: 比价匹配与多维评分 · FREIGHTSERVICE
- **Core message**: Pandas 向量化筛选 + 行业标准计费公式 + 三维加权评分，从万级数据中秒级返回最优方案。
- **Visualization**: `process_flow`
- **Content**:
  - **方案匹配**: Pandas 布尔索引向量化筛选 `mask = (df['Orig_Port'] == orig) & (df['Dest_Port'] == dest) & (df['Min_Weight'] <= w) & (df['Max_Weight'] >= w)` → 万级数据亚秒级
  - **成本计算**: `total_cost = max(Min_Cost, Rate × Weight)` — 行业标准规则：轻货按最低费用保障承运商收益，重货按实际重量体现规模效应
  - **三维加权评分**: Score = w₁×Cost_Score + w₂×Time_Score + w₃×Service_Score；cost 优先 (50/30/20) / time 优先 (30/50/20) / balanced (40/30/30)
  - **推荐理由**: LLM 生成自然语言推荐（基于真实数据，不编造方案）→ fallback 到模板生成；含成本优势对比、时效符合度、运输方式与服务级别说明

#### P10 — 核心模块：转运路由引擎

- **Layout**: Asymmetric split — 左 45% 算法说明，右 55% 转运示例图
- **Rhythm**: `anchor`
- **Title**: 转运路由引擎 · GRAPHROUTER
- **Core message**: 无直达路线时，BFS 搜索可行转运路径，自动返回转运方案或次优推荐，避免"无结果"的糟糕体验。
- **Visualization**: —
- **Content**:
  - **转运触发条件**: match_plans() 返回空 → GraphRouter.find_routes() 启动 BFS 搜索
  - **BFS 搜索策略**: 以起运港为起点，逐层搜索可达目的港的中转路径；每段独立匹配（港口 + 重量区间），累计成本与天数；转运惩罚 1 天/hop；最大深度 3 跳
  - **结果处理**: 满足时效的转运方案按总分排序推荐；不满足时效的保留为 fallback_transfer（次优推荐）+ fallback_reason 说明原因
  - **代码量**: graph_router.py 326 行，核心方法 find_routes() + _bfs_search() + _build_transfer_route()

#### P11 — 关键代码说明

- **Layout**: Three-column code cards — LLM 解析 / 比价匹配 / 转运搜索
- **Rhythm**: `dense`
- **Title**: 关键代码逻辑 · KEY CODE WALKTHROUGH
- **Core message**: 三段核心代码，每段 ≤30 行，展示系统最关键的技术实现。
- **Visualization**: —
- **Content**:
  - **LLM 意图解析** (`llm_service.py`): parse_agent_intent() — 正则快速路径 → LLM API 调用(temperature=0.1, max_tokens=4000) → JSON 提取 → 字段校验 → fallback；代码段展示 _extract_json() + _validate_ports() + classify_intent()
  - **比价匹配与计费** (`freight_service.py`): match_plans() — Pandas 向量化四条件筛选 + calculate_cost() — max(Min_Cost, Rate × Weight) + recommend_plan() — 时效过滤 + 成本排序 + 三维评分
  - **转运路由搜索** (`graph_router.py`): find_routes() — BFS 队列驱动，逐层匹配承运商报价，每段独立计费，累计总成本/天数，返回最优转运路径

---

### Part 5: 系统演示与测试 (P12–P13)

#### P12 — 系统演示：功能截图

- **Layout**: Full-bleed screenshot backgrounds — 两栏各半屏截图 + 标签说明
- **Rhythm**: `breathing`
- **Title**: 系统演示 · LIVE DEMO
- **Core message**: 从自然语言输入到方案推荐的完整链路，界面清晰、交互流畅。
- **Visualization**: —
- **Content**:
  - **截图 1 — 工作台主界面**: [🖼️ 放入系统主界面完整截图：展示 TopBar（LLM 连接状态 + 数据统计）+ QueryComposer（自然语言输入框 + 结构化表单）+ 比价结果区（PlanList + RecommendationSummary）]
  - **截图 2 — AI 智能体对话**: [🖼️ 放入 Agent 对话截图：展示用户输入"100kg 从大连到厦门，越快越好"→ AI 解析回复 → 推荐方案卡片]
  - **截图 3 — 数据管理界面**: [🖼️ 放入数据管理弹窗截图：展示 CSV/Excel 上传界面、数据预览表格]

#### P13 — 系统演示：测试效果

- **Layout**: KPI 大字报（顶部 4 个核心指标）+ 下方测试分层说明
- **Rhythm**: `anchor`
- **Title**: 测试成果 · TEST RESULTS
- **Core message**: 方案匹配 100%、运费计算 100%、NL 解析 92.9%、端到端 <2s——用数据闭环验证系统可靠性。
- **Visualization**: —
- **Content**:
  - **KPI 行**: `100%` 方案匹配准确率 | `100%` 运费计算准确率 | `92.9%` NL 意图解析准确率 | `<2s` 端到端响应时间
  - **分层测试结构**: 基础功能层（接口、计费、表单、导出）→ 场景增强层（时效优先、成本优先、缺失字段追问）→ 领域知识层（港口映射、重量区间、承运商规则）→ 异常边界层（无直达、超重、非法港口、空数据）
  - **BadCase 闭环**: 发现异常输入 → 定位解析/匹配/推荐原因 → 修复代码或规则 → 回归测试验证
  - **数据规模**: 10,277 条运行态报价记录 / 14 家承运商 / 8 个目的港 / 6 个智能体工具
  - [🖼️ 放入测试结果图表：评测指标对比表格或柱状图，标注基线 NL 74% → 优化后 92.9%]

---

### Part 6: 团队与项目总结 (P14–P19)

#### P14 — 小组分工与工作量

- **Layout**: Four-column profile cards — 每人一张卡片
- **Rhythm**: `anchor`
- **Title**: 团队分工与工作量 · TEAM &amp; WORKLOAD
- **Core message**: 四人分工明确、模块边界清晰、交付物可检查——项目经理 25%、前端 25%、AI 算法 30%、测试 20%。
- **Visualization**: `team_roster_cards`
- **Content**:
  - **邱卓昕 — 项目经理 (25%)**: 需求拆解与文档撰写 / 接口规范协调 / 前后端 + AI + 测试联调收口 / 答辩 PPT 与汇报主线 / 交付物：需求说明书、项目计划书、答辩 PPT、验收清单
  - **江梓杰 — 前端开发 (25%)**: Vue 3 工作台架构搭建 / 全部 12 个组件开发（QueryComposer / PlanList / RecommendationSummary / ProcessingTimeline / HistoryDrawer / AssistantBubble 等）/ Element Plus 集成与响应式适配 / 交付物：可操作工作台、组件化前端代码
  - **江皓然 — AI 算法 (30%)**: LLMService 意图解析引擎 / ToolManager 工具调用框架 / 多轮槽位补全与 Session 管理 / Agentic Chat 对话流程 / GraphRouter 转运路由引擎 / 提示词设计与迭代优化 / 交付物：LLMService (1869行)、ToolManager (386行)、GraphRouter (326行)
  - **沈飞扬 — 测试 (20%)**: 500 条基线 NL 测试用例设计 / 300 条分层测试集构建 / 异常边界 BadCase 回归 / 端口映射与承运商规则验证 / 交付物：基线评测报告、测试报告、优化报告、BadCase 分析

#### P15 — 项目难点与解决思路

- **Layout**: 四个 challenge→solution→effect 三联卡片（2×2 网格）
- **Rhythm**: `dense`
- **Title**: 技术难点与解决方案 · CHALLENGES &amp; SOLUTIONS
- **Core message**: 四大难点——LLM 输出不稳定、报价匹配组合复杂、无直达路线、工程演示可靠性——每个都有明确的解决路径和量化效果。
- **Visualization**: `challenge_solution_pairs`
- **Content**:
  - **难点 1 — LLM 输出不稳定**: JSON/字段可能漂移，解析失败链路中断 → 🛠 格式约束 + temperature=0.1 + JSON 提取容错 + 正则 fallback → ✅ NL 解析率 74% → 92.9%
  - **难点 2 — 报价匹配组合复杂**: 重量区间 × 港口 × 时效多条件组合，容易漏选/误选 → 🛠 Pandas 向量化四条件筛选 + 最大承重兜底 + 候选排序 → ✅ 100kg PORT08→PORT09 返回 6 个候选方案
  - **难点 3 — 无直达路线**: 直达为空时结果中断，用户体验差 → 🛠 GraphRouter BFS 搜索可行转运路径 + fallback 次优推荐 → ✅ 可返回转运/次优推荐，而非空结果
  - **难点 4 — 工程演示可靠性**: 环境差异影响演示效果 → 🛠 setup.bat / start.bat / run.py 一键启动 + 静态前端 + SQLite 兜底 → ✅ 本机服务可打开页面并返回接口数据

#### P16 — 项目创新点

- **Layout**: Three-column highlight cards — 每列一个创新点，大字标题 + 说明
- **Rhythm**: `anchor`
- **Title**: 项目创新点 · INNOVATIONS
- **Core message**: 三个维度的创新——架构创新（LLM + 规则引擎混合）、体验创新（多轮槽位补全）、工程创新（双数据源 + 一键启动）。
- **Visualization**: —
- **Content**:
  - **架构创新 — LLM + 规则引擎混合智能体**: AI 负责理解和表达，规则引擎保证计算 100% 准确。三层解析策略（正则 → LLM → fallback）兼顾速度与鲁棒性。6 工具 Agent 框架可扩展，新工具只需注册 ToolDefinition。
  - **体验创新 — 多轮槽位补全与智能追问**: 信息不全时主动追问而非返回错误。Session 管理支持上下文记忆。代码级 followup 解析避免不必要的 LLM 调用。自然语言 + 结构化表单双入口，兼顾灵活与精确。
  - **工程创新 — 双数据源 + 一键启动**: CSV 和 SQLite 数据源实现同一 BaseDataStore 抽象接口，零配置切换。setup.bat → run.py 一键启动，前端静态构建 + 后端 Uvicorn。用户可上传 CSV/Excel 动态更新运价数据。

#### P17 — 实训收获

- **Layout**: Three-column narrative cards — 技术能力 / 工程素养 / 团队协作
- **Rhythm**: `anchor`
- **Title**: 实训收获 · KEY LEARNINGS
- **Core message**: 6 周实训不仅是做一个项目，更是学会"如何把一个 AI 赋能的软件从 0 做到能答辩的 1"。
- **Visualization**: —
- **Content**:
  - **技术能力提升**: 掌握了 FastAPI + Vue 3 全栈开发能力；深入理解了 LLM Agent 工具调用、提示词工程、多轮对话管理；学会了将 AI 的不确定性（LLM 输出）与确定性（规则引擎）结合的系统设计方法；实践了 BFS 图搜索在物流转运场景中的应用
  - **工程素养养成**: 建立了"需求分析→架构设计→分阶段交付→测试闭环"的工程思维；学会了编写规范的软件文档（需求说明书、评测报告、测试报告）；掌握了 BadCase 驱动的迭代优化方法论——发现→定位→修复→回归
  - **团队协作经验**: 四人团队按模块分工、按交付物验收；项目经理协调接口 + 联调收口；前端/AI/测试独立开发、定期集成；每日进度同步 + 每周阶段评审

#### P18 — 不足与改进方案

- **Layout**: Two-column — 左列不足，右列改进方案（箭头连接）
- **Rhythm**: `dense`
- **Title**: 不足与改进方案 · GAPS &amp; IMPROVEMENTS
- **Core message**: 坦诚面对不足——NL 理解仍有边界 case、部署复杂度可降低、数据覆盖可扩展——每个不足都有具体的改进方向。
- **Visualization**: —
- **Content**:
  - **不足 1 — NL 解析准确率 92.9%，极端口语化/歧义输入仍会失败**: → 引入 Few-shot 示例库，对高频歧义模式建立专项处理规则；考虑微调小型 NL 模型做前置意图分类
  - **不足 2 — 部署依赖 Python 环境 + Node.js 构建，对非开发者不够友好**: → 打包为 Docker 镜像或单个 exe（PyInstaller + 内嵌静态文件）；提供云端 demo 地址
  - **不足 3 — 数据覆盖：当前仅 14 家承运商，目的港 8 个，未接入实时报价**: → 扩展承运商报价格式适配器，支持更多 CSV/API 数据源；研究对接实时物流 API 获取动态报价
  - **不足 4 — LLM 调用延迟 ~7s，用户体验可优化**: → 流式输出（SSE）逐 token 展示解析过程；前端骨架屏 + 处理动画减少等待焦虑；正则快速路径已覆盖 80% 场景（<50ms）

#### P19 — 致谢

- **Layout**: Single column centered — 简洁大字致谢 + 团队信息
- **Rhythm**: `breathing`
- **Title**: 谢谢 · THANK YOU
- **Core message**: 感谢指导教师和评审老师，PeppaPigFamily 团队致意。
- **Visualization**: —
- **Content**:
  - 大字 "谢谢"（60px SimHei，居中）+ 英文 "Thank You"
  - 项目名 + 团队名 + 成员名
  - 指导教师：郭芬、杜卿
  - 华南理工大学软件学院 · 2026

---

## X. Speaker Notes Requirements

- **Filename**: match SVG name (e.g., `01_cover.md`)
- **Total duration**: 10–12 分钟
- **Style**: 口语化答辩风格，每页 2–4 句关键讲述点
- **Purpose**: 答辩演示 — 说服评审老师项目完整、技术扎实、团队协作良好
- **Split**: `notes/total.md` → `notes/` per-page .md files via `total_md_split.py`

---

## XI. Technical Constraints Reminder

### SVG Generation Rules:
1. viewBox: `0 0 1280 720`
2. Background uses `<rect>` elements; dark theme #0A1628
3. `<foreignObject>` FORBIDDEN — text wrapping uses `<tspan>`
4. `rgba()` FORBIDDEN — transparency uses `fill-opacity` / `stroke-opacity`
5. FORBIDDEN: `mask`, `<style>`, `class`, `textPath`, `animate*`, `script`
6. `<use data-icon="..."/>` for icons; `tabler-outline` library, stroke-width 2
7. `<g id="...">` grouping on all logical elements (3–8 content groups per slide)
8. Image placeholders: dashed-border `<rect>` + centered label text "[放入XXX截图]"
9. Font stacks must end with pre-installed safe family

### PPT Compatibility:
- `<g opacity="...">` FORBIDDEN
- Image transparency via overlay mask layer
- Inline styles only; no external CSS
- `text-decoration`, `stroke-dasharray`, `stroke-linejoin` supported
