# 运输方案比价与优化智能体答辩ppt

- Source: `运输方案比价与优化智能体答辩ppt.pptx`
- Total slides: 18

## Slide 1

![Slide 1 Image 1](运输方案比价与优化智能体答辩ppt_files/image1.jpg)

![Slide 1 Image 2](运输方案比价与优化智能体答辩ppt_files/image2.png)

基于大模型的运输方案比价

与优化智能体

Freight Comparison and Optimization Agent

华南理工大学软件学院 · 团队 PeppaPigFamily

邱卓昕 项目经理 · 江梓杰 前端开发 · 江皓然 AI 算法 · 沈飞扬 测试

指导教师：郭芬、杜卿 · SCUT 2026

01 / 13

## Slide 2

![Slide 2 Image 3](运输方案比价与优化智能体答辩ppt_files/image2.png)

汇报目录

CONTENTS · keep the original story, strengthen the evidence

WHY · 行业痛点与需求

01

报价分散、组合复杂、结构化门槛高，传统结果缺少解释。

WHAT：系统功能与智能体流程

02

从自然语言需求到结构化订单、比价、评分、解释和报告导出。

HOW：架构、数据、算法与工程实现

03

Vue、FastAPI、LLMService、FreightService、GraphRouter 与 SQLite/CSV 数据源。

RESULT：测试结果、价值与展望

04

用数据、接口、截图和 BadCase 闭环

![Slide 2 Image 4](运输方案比价与优化智能体答辩ppt_files/image3.png)

Freight Comparison and Optimization Agent

02 / 13

## Slide 3

![Slide 3 Image 5](运输方案比价与优化智能体答辩ppt_files/image2.png)

项目背景与行业痛点

传统人工流程

本系统流程

1. 收集多份报价表

1. 自然语言或表单输入需求

2. 按港口、重量、时效手工筛选

2. 字段抽取与缺失追问

3. 逐项计算费用并比较

3. 自动匹配承运商报价

4. 人工解释为什么推荐

4. 费用、时效、服务综合评分

5. 数据更新后重新比一遍

5. 推荐理由与报告导出

报价表分散

组合条件复杂

输入门槛较高

推荐缺少解释

![Slide 3 Image 6](运输方案比价与优化智能体答辩ppt_files/image3.png)

Why we built it

03 / 13

## Slide 4

![Slide 4 Image 7](运输方案比价与优化智能体答辩ppt_files/image2.png)

我们的方案：从需求输入到方案推荐

输入需求

AI 解析

匹配报价

计算评分

推荐与解释

自然语言 / 表单

抽取字段 / 追问

承运商 / 区间

费用 / 时效 / 服务

最优方案 / 导出报告

FR1

FR2

FR3

FR4

订单信息录入

承运商匹配

运费计算

最优推荐

Cost = max(Min, Rate × Weight)

表单与自然语言双入口

港口、重量区间、时效过滤

多维评分 + 推荐理由

![Slide 4 Image 8](运输方案比价与优化智能体答辩ppt_files/image4.png)

运行截图证据

结构化输入后返回候选承运商、费用、时效、评分与推荐理由。

/api/compare ? ResultTable ? Recommendation

![Slide 4 Image 9](运输方案比价与优化智能体答辩ppt_files/image3.png)

What we built

04 / 13

## Slide 5

![Slide 5 Image 10](运输方案比价与优化智能体答辩ppt_files/image2.png)

分层系统整体架构

前端层

Vue 3 · Element Plus · Vite

接口与业务代码证据

CompareForm / ResultTable / ChatPanel / HistoryPanel

![Slide 5 Image 11](运输方案比价与优化智能体答辩ppt_files/image5.png)

API 层

FastAPI · Uvicorn

/api/compare · /api/agentic_chat · /api/statistics · /api/data_preview

智能体层

LLMService · ToolManager · Agentic Chat

意图识别、字段抽取、多轮槽位补全、工具调用

![Slide 5 Image 12](运输方案比价与优化智能体答辩ppt_files/image6.png)

业务层

FreightService · GraphRouter · 推荐评分

区间匹配、运费计算、综合评分、转运与次优方案

数据层

SQLite + CSV

FastAPI 路由 + FreightService 计费评分逻辑

10,277 条运行态报价记录，支持 CSV / Excel 更新

![Slide 5 Image 13](运输方案比价与优化智能体答辩ppt_files/image3.png)

Architecture evidence

05 / 13

## Slide 6

![Slide 6 Image 14](运输方案比价与优化智能体答辩ppt_files/image2.png)

分层系统整体架构

![Slide 6 Image 15](运输方案比价与优化智能体答辩ppt_files/image5.png)

前端层

Vue 3 · Element Plus · Vite

接口与业务代码证据

CompareForm / ResultTable / ChatPanel / HistoryPanel

API 层

FastAPI · Uvicorn

/api/compare · /api/agentic_chat · /api/statistics · /api/data_preview

智能体层

LLMService · ToolManager · Agentic Chat

意图识别、字段抽取、多轮槽位补全、工具调用

![Slide 6 Image 16](运输方案比价与优化智能体答辩ppt_files/image6.png)

业务层

FreightService · GraphRouter · 推荐评分

区间匹配、运费计算、综合评分、转运与次优方案

数据层

SQLite + CSV

FastAPI 路由 + FreightService 计费评分逻辑

10,277 条运行态报价记录，支持 CSV / Excel 更新

![Slide 6 Image 17](运输方案比价与优化智能体答辩ppt_files/image3.png)

Architecture evidence

05 / 13

## Slide 7

![Slide 7 Image 18](运输方案比价与优化智能体答辩ppt_files/image2.png)

分层系统整体架构

![Slide 7 Image 19](运输方案比价与优化智能体答辩ppt_files/image6.png)

前端层

Vue 3 · Element Plus · Vite

接口与业务代码证据

CompareForm / ResultTable / ChatPanel / HistoryPanel

![Slide 7 Image 20](运输方案比价与优化智能体答辩ppt_files/image5.png)

API 层

FastAPI · Uvicorn

/api/compare · /api/agentic_chat · /api/statistics · /api/data_preview

智能体层

LLMService · ToolManager · Agentic Chat

意图识别、字段抽取、多轮槽位补全、工具调用

业务层

FreightService · GraphRouter · 推荐评分

区间匹配、运费计算、综合评分、转运与次优方案

数据层

SQLite + CSV

FastAPI 路由 + FreightService 计费评分逻辑

10,277 条运行态报价记录，支持 CSV / Excel 更新

![Slide 7 Image 21](运输方案比价与优化智能体答辩ppt_files/image3.png)

Architecture evidence

05 / 13

## Slide 8

![Slide 8 Image 22](运输方案比价与优化智能体答辩ppt_files/image2.png)

团队分工与产出

角色

模块

产出物

交付结果

邱卓昕

需求拆解、接口协调、联调收口

汇报主线、验收清单、交付文档

确保前后端、AI、测试可以合到同一演示链路

项目经理

江梓杰

- Vue 工作台、表单、结果、历史、助手
- 组件

CompareForm / ResultTable / ChatPanel

形成可操作工作台

前端开发

江皓然

LLM 解析、工具调用、多轮槽位补全

LLMService / ToolManager / Agentic Chat

把自然语言输入转入可执行比价工具链

AI 算法

沈飞扬

分层测试、BadCase 回归、异常边界

300 条分层测试、500 条基线测试口径

用测试闭环支撑系统稳定可用结论

测试

分工边界

验收方式

按模块协作

每个角色都对应可检查产出：页面、接口、服务、测试与文档。

![Slide 8 Image 23](运输方案比价与优化智能体答辩ppt_files/image3.png)

Team delivery

06 / 13

### Speaker Notes

团队分工按模块和交付物划分。项目经理负责需求拆解、联调和交付收口，前端负责可操作工作台，AI 负责解析与工具调用，测试负责分层用例、异常边界和 BadCase 回归。

## Slide 9

![Slide 9 Image 24](运输方案比价与优化智能体答辩ppt_files/image2.png)

六周开发迭代

工程化收口证据

setup.bat · start.bat · stop.bat · run.py · README.md

WEEK 1-2

WEEK 3-4

WEEK 5-6

MVP 和基线

AI 增强与数据扩展

修复与最终交付

· 需求文档与接口字段对齐

· 引入 Agent 工具调用框架

· 统一双轨参数校验

· 前后端基础联调

· 数据扩展到运行态万级报价

· 新增转运/次优推荐表达

· 500 条基础测试用例

· 300 条分层测试集

· setup/start/run 开箱即用

NL 基线：74%

NL 解析：92.9%（源 PPT 口径）

收口：演示、测试、文档

![Slide 9 Image 25](运输方案比价与优化智能体答辩ppt_files/image3.png)

Six-week iteration

07 / 13

## Slide 10

![Slide 10 Image 26](运输方案比价与优化智能体答辩ppt_files/image2.png)

AI 智能体核心功能演示

自然语言输入

意图识别

字段抽取

缺失追问

工具调用

推荐反馈

用户一句话描述

compare_freight

weight / ports

槽位补全

compare()

解释 + 结果

![Slide 10 Image 27](运输方案比价与优化智能体答辩ppt_files/image7.png)

![Slide 10 Image 28](运输方案比价与优化智能体答辩ppt_files/image9.png)

真实示例：运行态观测

用户输入：“我有 100kg 货从大连到厦门，越快越好”

observed via /api/agentic_chat

{ reply_type: "clarification",

intent: "compare_freight",

![Slide 10 Image 29](运输方案比价与优化智能体答辩ppt_files/image8.png)

missing_fields: ["orig_port","dest_port"],

parse_source: "llm" }

说明：这证明槽位追问链路存在；当前中文港口示例未包装成“已完美解析”。

前端 Agent 执行状态 + ToolManager 代码 + API 观测样例

![Slide 10 Image 30](运输方案比价与优化智能体答辩ppt_files/image3.png)

Agent demo

08 / 13

## Slide 11

![Slide 11 Image 31](运输方案比价与优化智能体答辩ppt_files/image2.png)

AI 智能体核心功能演示

![Slide 11 Image 32](运输方案比价与优化智能体答辩ppt_files/image9.png)

自然语言输入

意图识别

字段抽取

缺失追问

工具调用

推荐反馈

用户一句话描述

compare_freight

weight / ports

槽位补全

compare()

解释 + 结果

![Slide 11 Image 33](运输方案比价与优化智能体答辩ppt_files/image7.png)

真实示例：运行态观测

用户输入：“我有 100kg 货从大连到厦门，越快越好”

observed via /api/agentic_chat

{ reply_type: "clarification",

intent: "compare_freight",

![Slide 11 Image 34](运输方案比价与优化智能体答辩ppt_files/image8.png)

missing_fields: ["orig_port","dest_port"],

parse_source: "llm" }

说明：这证明槽位追问链路存在；当前中文港口示例未包装成“已完美解析”。

前端 Agent 执行状态 + ToolManager 代码 + API 观测样例

![Slide 11 Image 35](运输方案比价与优化智能体答辩ppt_files/image3.png)

Agent demo

08 / 13

### Speaker Notes

这一页重点说明智能体不是普通聊天。它要识别用户意图，抽取重量、港口和偏好字段，遇到缺失信息时追问，然后调用比价工具生成推荐反馈。当前运行态证明槽位补全链路存在，结构化输入也已经可以完整完成推荐。

## Slide 12

![Slide 12 Image 36](运输方案比价与优化智能体答辩ppt_files/image2.png)

项目测试成果

10,277

14

8

6

运行态报价记录

承运商

目的港

智能体工具

![Slide 12 Image 37](运输方案比价与优化智能体答辩ppt_files/image10.png)

![Slide 12 Image 38](运输方案比价与优化智能体答辩ppt_files/image11.png)

分层测试结构

基础功能：接口、计费、表单、导出

场景增强：时效优先、成本优先、缺失字段

领域知识：港口映射、重量区间、承运商规则

接口证据

异常边界：无直达、超重、非法港口、空数据

/api/statistics 返回运行态数据；/api/data_preview 证明报价数据可分页读取。

源 PPT 记录：300 条分层测试 + 500 条基线测试。

BadCase 闭环：

发现异常输入 → 定位解析/匹配/推荐原因 → 修复代码或规则 → 回归测试验证。

![Slide 12 Image 39](运输方案比价与优化智能体答辩ppt_files/image3.png)

Testing evidence

09 / 13

## Slide 13

![Slide 13 Image 40](运输方案比价与优化智能体答辩ppt_files/image2.png)

项目测试成果

用运行态接口、数据规模和测试口径说明系统可验证

/api/status + /api/statistics

![Slide 13 Image 41](运输方案比价与优化智能体答辩ppt_files/image10.png)

10,277

14

8

6

运行态报价记录

承运商

目的港

智能体工具

![Slide 13 Image 42](运输方案比价与优化智能体答辩ppt_files/image11.png)

分层测试结构

基础功能：接口、计费、表单、导出

场景增强：时效优先、成本优先、缺失字段

领域知识：港口映射、重量区间、承运商规则

接口证据

异常边界：无直达、超重、非法港口、空数据

/api/statistics 返回运行态数据；/api/data_preview 证明报价数据可分页读取。

源 PPT 记录：300 条分层测试 + 500 条基线测试。

BadCase 闭环：

发现异常输入 → 定位解析/匹配/推荐原因 → 修复代码或规则 → 回归测试验证。

![Slide 13 Image 43](运输方案比价与优化智能体答辩ppt_files/image3.png)

Testing evidence

09 / 13

## Slide 14

![Slide 14 Image 44](运输方案比价与优化智能体答辩ppt_files/image2.png)

项目测试成果

用运行态接口、数据规模和测试口径说明系统可验证

/api/data_preview

![Slide 14 Image 45](运输方案比价与优化智能体答辩ppt_files/image11.png)

10,277

14

8

6

运行态报价记录

承运商

目的港

智能体工具

![Slide 14 Image 46](运输方案比价与优化智能体答辩ppt_files/image10.png)

分层测试结构

基础功能：接口、计费、表单、导出

场景增强：时效优先、成本优先、缺失字段

领域知识：港口映射、重量区间、承运商规则

接口证据

异常边界：无直达、超重、非法港口、空数据

/api/statistics 返回运行态数据；/api/data_preview 证明报价数据可分页读取。

源 PPT 记录：300 条分层测试 + 500 条基线测试。

BadCase 闭环：

发现异常输入 → 定位解析/匹配/推荐原因 → 修复代码或规则 → 回归测试验证。

![Slide 14 Image 47](运输方案比价与优化智能体答辩ppt_files/image3.png)

Testing evidence

09 / 13

## Slide 15

![Slide 15 Image 48](运输方案比价与优化智能体答辩ppt_files/image2.png)

四大技术难点与解决方案

LLM 输出不稳定

报价匹配复杂

无直达路线

工程演示可靠性

问题：JSON / 字段可能不稳定

问题：重量区间、港口、时效组合多

问题：直达为空时结果容易断掉

问题：环境差异会影响演示

影响：解析失败、链路中断

影响：漏选或误选方案

影响：无法给出替代路径

影响：系统可用性难以证明

解决：区间匹配、最大承重兜底、候选排序

解决：setup/start/run 脚本、静态前端、SQLite 兜底

解决：格式约束、低温采样、JSON 提取、字段容错

解决：GraphRouter BFS 搜索可行转运路径

效果：源 PPT 记录解析率从 74% 提升到 92.9%

效果：100kg PORT08→PORT09 返回 6 个候选方案

效果：可返回转运/次优推荐，而不是空结果

效果：本机服务可打开页面并返回接口数据

LLMService / ToolManager

FreightService.match_plans()

GraphRouter.find_routes()

run.py / start.bat

LLMService / FreightService / GraphRouter / run.py：分别支撑解析、计费、转运搜索和演示启动

![Slide 15 Image 49](运输方案比价与优化智能体答辩ppt_files/image3.png)

Technical challenges

10 / 13

## Slide 16

![Slide 16 Image 50](运输方案比价与优化智能体答辩ppt_files/image2.png)

项目核心价值

对用户

对承运商

对工程交付

自然语言降低使用门槛

报价数据可 CSV / Excel 导入

数据、接口、前端形成闭环

推荐结果有成本、时效、服务解释

运价区间自动参与匹配

LLM 失败时仍保留结构化入口

结构化表单可兜底完成比价

数据更新后可快速重跑比价

启动脚本与文档支持复现

example: V444_2 · $19.03 · score 0.887

records: 10,277 · carriers: 14

setup · start · run · docs

![Slide 16 Image 51](运输方案比价与优化智能体答辩ppt_files/image3.png)

Core value

11 / 13

## Slide 17

![Slide 17 Image 52](运输方案比价与优化智能体答辩ppt_files/image2.png)

系统优化方向与未来拓展

![Slide 17 Image 53](运输方案比价与优化智能体答辩ppt_files/image12.png)

结果表达与报告导出

推荐理由结构化、方案详情对比、导出报告样式继续增强。

部署能力

更稳定的一键启动、数据持久化策略、服务映射和演示环境检查。

![Slide 17 Image 54](运输方案比价与优化智能体答辩ppt_files/image13.png)

报价接入与数据治理

更多承运商报价格式适配，字段映射、清洗校验与版本管理。

数据能力

更多报价格式适配，OCR / PDF 报价单导入，数据清洗和字段映射增强。

已有基础：启动脚本、组件化前端、接口层与数据源。

![Slide 17 Image 55](运输方案比价与优化智能体答辩ppt_files/image3.png)

Future roadmap

12 / 13

## Slide 18

谢谢

基于大模型的运输方案比价与优化智能体

Freight Comparison and Optimization Agent

华南理工大学软件学院 · 团队 PeppaPigFamily

邱卓昕 · 江梓杰 · 江皓然 · 沈飞扬

指导教师：郭芬、杜卿 · SCUT 2026

13 / 13
