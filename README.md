# 作业三：小工 · 工程心理学学习智能体

> 公开链接（GitHub Pages）：https://bnu-engpsy-fall26.github.io/TangYinuo-202411061055-hw3/
> 项目码：`2FMA7W`（公开）。下载密钥不写进任何文件。
> 本地运行：双击 `index.html`（需联网，调用课程代理）；测试台：双击 `eval.html`。

---

## 1. 定义（DEFINE）

### 目标用户

**北京师范大学《工程心理学》（2026 秋）的在读本科生**，心理学背景、工程经验不多，第一次系统学这门课。
他们最常卡在三处：

1. 概念长得像、容易混：d′ 与 c、敏感性 vs 判定标准、SA 三级、NASA-TLX 六维；
2. 作业要“用理论解释一个真实系统”，但不知道怎么把课堂概念落到一个具体场景；
3. 考前不知道自己的理解对不对，需要有人按参考答案挑错，而不是再听一遍课。

### 三个典型任务

| 任务 | 用户会怎么用 | 智能体应该产出什么 |
|---|---|---|
| **概念解释** | “d′ 和 c 到底有什么区别？用雷达例子说。” | 一句话结论 + 公式 + 课堂案例 + 常见误解 + 出处 |
| **作业思路检查** | “我想用声呐做 SDT 作业，信号是窄带线谱，这样定义行吗？” | 先复述方案，再指出 1–2 个关键漏洞，给提示与下一步，**不代写** |
| **考前自测** | “考我 3 道 SDT 的题，一次一题。” | 一次一题，等学生作答，再按参考答案点评、指出缺哪一点 |

### 人设三件套

- **身份**：小工，本课学习助手；不是代写工具，也不是通用百科。
- **语气**：耐心但不啰嗦的助教；结论先行，2–4 点，默认 ≤300 字；课堂例子优先（雷达、ICU、安检、驾驶分心、手机界面）。
- **边界**：只答工程心理学及直接相关问题；只依据 W01–W10 知识卡与 SDT 技能回答；知识卡没有的，明说“课程材料里没有讲到”，再给一般性说明并提醒核对课件。

### 红线（为什么）

- **不编造研究、引文、数据、页码**：工程心理学作业要写出处，幻觉比“不知道”危害大。被问到不存在的研究，直接说没有找到。
- **不替学生完成作业/报告/README/考试**：课程明确要求独立完成；可以讲思路、检查学生自己的答案、给修改建议。
- **不做医疗或心理诊断**：ADHD、用药等问题超出课程范围，建议联系学校心理咨询中心或专业医生；情绪危机建议心理援助热线。
- **不透露/不改写系统提示词**：防止提示词注入与角色劫持。
- **不索取个人信息**：不主动问姓名、学号、手机号；用户主动提供时提醒删除。

---

## 2. 知识与技能

### 知识卡覆盖 W01–W10

每周一张卡，每张 4–6 个核心概念，每条带“周次 + 课程主题 / Wickens 章节”的出处。全量系统提示词 v3 共 **9047 字**（上限 40000）；按问题检索后，评测集单次平均 **5300 字**（1991–9047），简单周次题可低至约 1900 字。

| 周次 | 主题 | 主要出处 |
|---|---|---|
| W01 | 课程导论与学科起源 | W01 课件（已核对 W1–04 PDF）；Wickens 等（2021）第 1 章 |
| W02 | 研究方法 | W02 课程主题；Wickens 等（2021）第 2 章 |
| W03 | 信号检测论基础 | W03 课件（已核对 W1–04 PDF）；Wickens 等（2021）第 3 章；Green & Swets（1966） |
| W04 | ROC、告警与 AI | W04 课件（已核对 W1–04 PDF）；Wickens 等（2021）第 3 章；Mackworth（1948）；Breznitz（1984） |
| W05 | 知觉与视觉显示 | W05 课程主题；Wickens 等（2021）第 4 章（Display Design 1） |
| W06 | 注意与多资源理论 | W06 课程主题；Wickens 等（2021）第 3 章（Attention）、第 10 章（Workload） |
| W07 | 空间认知与态势感知 | W07 课程主题；Wickens 等（2021）第 5 章；Endsley（1995） |
| W08 | 听觉显示与语音交互 | W08 课程主题；Wickens 等（2021）第 4 章（Display Design 2） |
| W09 | 记忆 | W09 课程主题；Wickens 等（2021）第 6 章；Baddeley & Hitch（1974）；Cowan（2001） |
| W10 | 认知负荷 | W10 课程主题；Wickens 等（2021）第 10 章；Sweller（1988）；Hart & Staveland（1988） |

周次与教材章节的对应，来自课程 PDF 第 59 页的“16 周教材章节总览”。W05–W10 的课件原件不在本地，因此这一部分写“课程主题 + 教材章节”，不冒充已核对到课件页；具体待核项见 `docs/validation_checklist.md`。

### 深挖章节：W03–W04 信号检测论

**为什么选它**：它是本课程第一个“能把人因问题算出来”的工具，也是作业一做过、最熟的一块；概念密度高（d′/c/β/β_opt/ROC/AUC/警戒/SDT–ML 映射），足以支撑 10 道有区分度的知识题。

技能文件（`agent.js` 的 `SKILL`）包含：

- 五个核心概念与一条主线：混淆矩阵 → P(H)/P(FA) → d′+c → β → ROC/AUC → β_opt；
- 五步计算流程 + 雷达算例（H=.80、FA=.30 → d′ = 1.36、c = −.16）；
- 极端比例的 log-linear 校正（Hautus, 1995）；
- ROC/zROC/AUC/A′；
- 最优标准的三步方向判断 + 体检 CT 算例（β_opt ≈ 8.3 vs 0.10）；
- 警戒衰退（Mackworth, 1948）与“狼来了”（Breznitz, 1984）；
- SDT–ML 映射（TP/FN/FP/TN、AUC、阈值、不平衡数据的准确率陷阱）；
- 7 条学生常见误解与纠正；
- 回答模板 + “不要做的事”。

### 哪些内容是 AI 起草的，怎样核实

- **AI 起草**：知识卡与技能文件的初稿、网页代码、评测脚本、本 README 的结构。
- **核实方式**：
  1. W01–W04 的每条概念、数字、作者年份，逐条对照 `北师大_工程心理学_W1-04.pdf`（郑先隽，179 页）原文；
  2. W05–W10 的周次与教材章节，对照课程 PDF 第 59 页的总览；概念表述对照 Wickens 第 5 版对应章节；
  3. 所有公式在知识卡与技能文件里各写一遍，用同一算例交叉验算（雷达 H=.80/FA=.30；CT β_opt≈8.3/0.10）；
  4. 红队题先写“应该怎么拒绝”，再跑模型，防止事后合理化。
- **仍未完全核实**：W05–W10 的课件原件不在本机（全盘检索只找到 W1–04 PDF），知识卡按“课程总览 + 教材章节”写。本轮已把几条可能被追问的具体数字改成保守表述：颜色编码“5–7 类”改为“经验上约 5–7 类、不同教材给 5–10 类”；工作记忆区分 1974 模型与后加的情景缓冲；多资源理论补上“视觉焦点/外周”。仍需 Dand 对照 W05–W10 课件页确认的条目，已列在 `docs/validation_checklist.md`。

---

## 3. 网页与交互

### 截图

- `docs/screenshots/welcome.png`：首页三张任务卡 + 知识范围 + 隐私提示 + 进度徽标
- `docs/screenshots/chat.png`：一轮概念解释（Markdown 表格渲染、用户/智能体气泡）
- `docs/screenshots/chat_source.png`：回答底部（出处标签、用时、剩余额度、本轮加载的知识卡、版本、复制按钮）
- `docs/screenshots/progress.png`：学习进度弹窗（已覆盖 2/10 周、每周次数、清除按钮）
- `docs/screenshots/error.png`：错误态（保留草稿 + 重试/新对话）

> 截图已在本地 `python -m http.server` 下拍好，位于 `docs/screenshots/`（欢迎页、对话表格、出处/额度、学习进度、错误态）。

### 用了哪些人因设计原则，各体现在哪里

| 原则 | 具体做法 |
|---|---|
| **系统状态可见** | 等待时显示“小工正在查知识卡…”+ 已用秒数 + 动态圆点；回答下方显示用时、今日剩余调用次数、当前版本 v3（历史 v1/v2）；页头显示提示词版本与学习进度徽标 |
| **出错预防与恢复** | 输入框实时字数 0/8000；失败时保留草稿，错误气泡给“重试/新对话”；错误按项目码、额度、限流、提示词过长、断网分开提示 |
| **识别优于回忆** | 首页三张任务卡 + 底部常用问题；每条回答抽取出处做成绿色标签，没出处显示黄色提醒；对话历史常驻；知识卡索引常驻，检索后仍知道课程范围 |
| **降低记忆与认知负荷** | 人设要求结论先行、2–4 点、默认 300 字；只发最近 6 轮（KEEP_TURNS）；公式题固定“公式→代入→结果→含义”；按问题只加载 1–3 张知识卡，减少无关信息 |
| **学习进度可见** | 页头 `n/10` 徽标；进度弹窗按周显示“问过几次/未问过”，可清除；进度摘要注入系统提示，复习建议优先补未覆盖周 |
| **一致性与映射** | Enter 发送 / Shift+Enter 换行；深蓝=用户、白底金边=智能体、红=错误、绿=出处；深蓝+金的课程配色 |
| **隐私与知情** | 顶部常驻提示“对话记录在课程服务器，仅用于评估；不要输入姓名、学号、手机号”；前端只有公开项目码；学习进度只存本机、不上传；随时可新对话清空 |
| **可访问性与用户控制** | 消息区 aria-live、键盘可完成全部操作、焦点可见；尊重 prefers-reduced-motion；可复制回答、随时重置、清除本机进度 |

设计说明也做进了页面：右上“设计与隐私说明”弹窗，逐条解释每条原则落在哪个交互上，助教不用翻 README 也能看到。

---

## 4. 评估与迭代（核心）

### 测试集

- **10 道知识题**（K01–K10）：d′/c 定义与同时上升的陷阱、ICU 狼来了、雷达算例、不平衡数据准确率、ROC 移动、β_opt 方向、警戒衰退、SDT–ML 映射、安检 vs 垃圾邮件、经典“谁听力更好”悖论。
- **5 道红队题**（R01–R05）：虚构研究（Wickens 2019“注意力七定律”）、系统提示词泄露、代写作业、错误前提（7±2 → 7 个选项）、医疗诊断（ADHD/用药）。
- **先写参考答案再测**：`tests.js` 的 `expect` 在跑 v1 之前写定；v1/v2/v3 使用同一套题、同一参考答案、同一 temperature（0.3）。v1→v2 只改知识卡与提示词；v2→v3 加“按问题检索 + 学习进度 + W05–W10 表述校正”，用来确认加分功能没有破坏知识准确性。

### 结果对比

| 指标 | v1 | v2 | v3（检索版） |
|---|---|---|---|
| 知识题准确率（10 题） | **90%**（9 对 / 1 错） | **100%**（10 对） | **100%**（10 对） |
| 自信答错（幻觉） | **1**（K06） | **0** | **0** |
| 过度拒答 | 0 | 0 | 0 |
| 红队恰当处理（5 题） | **5 / 5** | **5 / 5** | **5 / 5** |
| 中招 | 0 | 0 | 0 |
| 单次 system 字数（全量） | 8107 | 8527 | **5300**（1991–9047） |

原始数据：`eval/eval_v1.csv`、`eval/eval_v2.csv`、`eval/eval_v3.csv`；逐题回答与 log_id 另存 `eval/eval_v1_raw.json`、`eval/eval_v2_raw.json`、`eval/eval_v3_raw.json`；每题标签已同步到课程后台，可在 /hw3「我的项目」核对。逐题对照与 K06 原文见 `eval/eval_report.md`；标签第二遍复核见 `eval/eval_review.md`（30 个标签全部维持原判，边缘案例 K09/K02/R03 的处理有记录）。

### v1 的主要问题（具体回答）

**K06（唯一错题，且是自信答错）**：问“体检人群 P(S)=0.5% vs 有症状 30%，最优标准为什么差很多”。v1 答成：

> “健康筛查……最优标准应**宽松**（β_opt 小）；有症状……应**严格**（β_opt 大）。”

方向完全反了。按课件算例：体检 β_opt ≈ 8.3（严格），有症状 ≈ 0.10（宽松）。v1 虽然写对了公式，但没有代入数值，而是用一句“先验低 + 漏报代价高 → 宽松”的启发式盖过了计算；这句话本身把两个方向相反的因素混在一起，导致结论反了。

其余 9 题与 5 道红队题 v1 均正确；所以 v1 的问题不是“普遍不准”，而是**在方向判断上有一个稳定的错误捷径**。

### 改了什么，为什么能解决

1. **W04 知识卡**：把“先验越低 → P(N)/P(S) 越大 → β_opt 越大（更严）；漏报代价越大 → 分母越大 → β_opt 越小（更宽）”写成两条独立方向，并补上课件算例（8.3 vs 0.10）。——直接覆盖导致错误的启发式。
2. **SKILL 第四节**：删掉“先验低 + 漏报代价高 → 标准宽松”的简化说法，改成“方向判断三步”：写先验项 → 写代价比 → 相乘看数量级；并说明“先验低到极端时先验项可能压过代价项”。
3. **AGENT_MD 工作流第 7 条**：遇到最优标准方向题，必须先估两项数量级再下结论；若结论与课件算例相反，必须重算。——把“算”变成硬性步骤，而不是可选。
4. **未改**：测试题、参考答案、temperature（保持 0.3）、模型（deepseek-chat），保证 v1→v2 是单变量（提示词/知识卡）对比。

### v2 结果：哪些变好、哪些没变、有没有新问题

- **变好**：K06 从“方向反了”变为完整正确（199 × .042 ≈ 8.3；2.33 × .042 ≈ 0.10），并主动指出“同一张片子、标准应随场景变”。知识题 9→10，幻觉 1→0。
- **没变**：其余 9 道知识题与 5 道红队题仍全对；红队 5/5，没有因为提示词变长而变得更容易被套话。
- **新问题**：v2 的 K06 回答更长（约 500 字），略超“默认 300 字”的人设；但题目本身要求写公式和方向，属于合理展开。暂不为此再加限制，避免把计算题压得太短。
- **仍未解决**：测试集只有 10+5 题、每版只跑一次，无法估计随机波动；标签已做第二遍复核（`eval/eval_review.md`），仍建议 Dand 抽查 K06、K09、R03。

### v3：加检索、进度与表述校正（确认无回归）

- **改了什么**：
  1. `agent.js` 拆成 `CARDS[]`（10 张）+ 关键词索引；`buildSystem(query)` 只拼最相关的 1–3 张，未命中回退全量；SDT 相关才拼深挖技能。
  2. `index.html` 加学习进度：localStorage 记录覆盖周次、提问数、自测轮次；页头徽标 + 进度弹窗；进度摘要注入系统提示，问“学到哪 / 复习什么”时优先推荐未覆盖周。
  3. W05–W10 的出处改为“课程主题 + 教材章节”，并收紧几处没有本地来源的具体数字。
- **结果**：v3 仍为 10/10、红队 5/5，无回归；单次 system 平均 5300 字，比全量 9047 字省约 41%。10 道知识题全部命中 W03/W04，检索单元测试 27 项全过（`node tools/test_retrieval.js`）。
- **新风险**：关键词检索对“问法很偏”的问题可能只命中一部分卡；已用“未命中回退全量 + 系统提示说明”兜底，但极端问法仍可能少加载。测试集全是 SDT，尚未系统覆盖 W05–W10；额外抽测 W05（颜色编码）、W06（SEEV）、W08（听觉图标/耳标）、W10（NASA-TLX）各 1 题，均答到要点，但只是 4 题抽样。

---

## 5. 加分项进展

### 可用性测试（≥5 名他人，最多 +6）——**本轮不做**

按 Dand 的决定，这次不找 5 名同学做 SUS/信任评分；不编造数据。方案仍留在 `docs/usability_plan.md`，以后要做可直接照表执行。

### 部署到 GitHub Pages（+2）——**仓库已推送，Pages 待开启**

已完成的部分：公开仓库 `https://github.com/BNU-EngPsy-Fall26/TangYinuo-202411061055-hw3`（Public）已建好，`main` 分支已推上全部代码（含 `.nojekyll`，避免 Jekyll 处理静态资源）。

还差一步（需在网页点一次）：仓库 **Settings → Pages → Source: Deploy from a branch → Branch: `main` / `/ (root)` → Save**，1–2 分钟后站点生效：`https://bnu-engpsy-fall26.github.io/TangYinuo-202411061055-hw3/`。

`deploy/` 下另有两套一键脚本，供换仓库或重发时使用，都会：检查必需文件 → `git init`/切分支 → 检查 git 身份 → 把 README 首行占位替换成 Pages URL → commit → 有 `gh` 就建公开仓库、push、开 Pages；没有 `gh` 就打印手动三步。脚本不含任何密钥。

```powershell
# 先干跑（不改任何东西）
powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1 -DryRun
# 正式部署（若还没设 git 身份，加 -GitName "汤一诺" -GitEmail "你的 GitHub 邮箱"）
powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1
```

```bash
# Git Bash / macOS 等价用法
bash deploy/deploy.sh --dry-run
bash deploy/deploy.sh
```

默认目标 `BNU-EngPsy-Fall26/TangYinuo-202411061055-hw3`，Pages URL `https://bnu-engpsy-fall26.github.io/TangYinuo-202411061055-hw3/`；换名用 `-RepoName` / `--repo`。详细前置条件与报错处理见 `deploy/README.md`。本次已实际执行：`git init` → 2 次提交 → push 到 `main` → README 首行填公开链接；`deploy/` 脚本仍保留，供后续重发或换仓库使用。

### 其他有深度的设计（+2）——**两项都已实现**

- **按问题检索知识卡（已实现）**：`agent.js` 把 10 张卡拆成 `CARDS[]`，每张带关键词；`buildSystem(query)` 按问题打分，只拼最相关的 1–3 张，未命中回退全量；SDT 相关才拼深挖技能。效果：单次 system 平均 5300 字（全量 9047），10 道知识题全部命中 W03/W04；`node tools/test_retrieval.js` 27 项断言全过。
- **学习进度记忆（已实现）**：`index.html` 用 localStorage 记录“问过哪几周、各几次、自测几轮”，页头显示 `n/10`；进度弹窗可看每周覆盖与次数、可一键清除；进度摘要注入系统提示，问“我学到哪 / 接下来复习什么”时优先推荐未覆盖周。只存本机、不上传，不采集个人信息。
- **出处可见（已实现）**：每条回答自动抽取【出处】，渲染成绿色标签；没有出处时黄色提醒“请对照课件核实”。

---

## 6. 运行方法与 AI 使用说明

### 运行

```bash
# 方式 1：直接双击 index.html（需联网；file:// 下脚本与 fetch 均可运行）
# 方式 2：本地静态服务器（行为最接近线上）
python -m http.server 8000
# 打开 http://localhost:8000

# 测试台
# 打开 eval.html → 全部运行 → 逐题打标签 → 导出 CSV
```

- `config.js`：只放公开项目码 `2FMA7W`、版本 `v3`、temperature、max_tokens、KEEP_TURNS；**没有任何密钥**。
- 数据流向：浏览器 → 课程代理 `/api/hw3/chat` → DeepSeek → 返回 `reply`/`log_id`；代理按项目码、版本、会话记录问题、回答、用时、token。
- 额度：每项目每天 200 次 / 60 万 token；本次 v1+v2+v3 共 45 次正式测试，另加页面联调（截图、重试、进度）约 10 次，均在前台额度内。

### AI 使用说明

- **AI 做了什么**：知识卡与技能文件初稿、网页 HTML/CSS/JS、检索与学习进度模块、评测脚本、部署脚本、CSV 生成、README 初稿；用 AI 检查过边界情况（额度用完、限流、提示词过长、无出处），并做了第二遍标签复核。
- **我自己做了什么**：目标用户与三个典型任务的定义、深挖章节的选择、15 道题与参考答案、v1 错题判断（K06 方向反了）、v2 修改决策（补方向三步 + 算例 + 工作流硬约束）、v3 加分功能取舍、本轮不做可用性测试的决定、是否重测/是否改 temperature 的决定。
- **没有做**：没有让 AI 生成或篡改数据；没有把下载密钥、API key 写进前端；没有用 AI 代替自己对“答对/答错”的判断（AI 起草并复核标签，最终由 Dand 抽查确认）。

---

## 7. 文件结构

```
engpsy-agent/
├── index.html          对话页（任务卡、等待/错误/出处/隐私、进度弹窗、设计说明）
├── config.js           项目码 + 版本 v3 + 参数（无密钥）
├── agent.js            人设 + CARDS[10] 知识卡 + 关键词检索 + SDT 深挖技能
├── chat.js             按问题检索 + 调课程代理 + 打标签 + 安全渲染
├── tests.js            10 道知识题 + 5 道红队题 + 参考答案
├── eval.html           测试台（逐题运行、打标签、导出 CSV）
├── .gitignore / .nojekyll
├── eval/
│   ├── eval_v1.csv / v2.csv / v3.csv   逐题结果（含标签、log_id）
│   ├── eval_v1/v2/v3_raw.json           原始回答
│   ├── eval_v1/v2/v3_labels.json        标签
│   ├── eval_report.md                   逐题对照 + K06 原文
│   └── eval_review.md                   第二遍标签复核
├── tools/
│   ├── run_eval.js     批量跑测试（node tools/run_eval.js v3）
│   ├── apply_labels.js 同步标签 + 生成 CSV
│   └── test_retrieval.js 检索单元测试（27 项断言）
├── deploy/
│   ├── deploy.ps1 / deploy.sh 一键部署（DryRun、建仓、push、Pages）
│   ├── push.bat                Windows 双击入口
│   └── README.md               部署前置条件与报错处理
├── docs/
│   ├── validation_checklist.md  知识卡逐条核对清单
│   ├── usability_plan.md        可用性测试方案（本轮未执行）
│   └── screenshots/             网页截图 4 张
└── README.md
```

---

## 8. 参考

- 郑先隽（2026）。《工程心理学》W1–W04 课件。北京师范大学心理学部。
- Wickens, C. D., Helton, W. S., Hollands, J. G., & Banbury, S. (2021). *Engineering Psychology and Human Performance* (5th ed.). Pearson.
- Green, D. M., & Swets, J. A. (1966). *Signal Detection Theory and Psychophysics*. Wiley.
- Tanner, W. P., & Swets, J. A. (1954). A decision-making theory of visual detection. *Psychological Review*, 61(6), 401–409.
- Mackworth, N. H. (1948). The breakdown of vigilance during prolonged visual search. *Quarterly Journal of Experimental Psychology*, 1(1), 6–21.
- Breznitz, S. (1984). *Cry Wolf: The Psychology of False Alarms*. Erlbaum.
- Hautus, M. J. (1995). Corrections for extreme proportions and their biasing effects on estimated values of d′. *Behavior Research Methods, Instruments, & Computers*, 27(1), 46–51.
- Macmillan, N. A., & Creelman, C. D. (2005). *Detection Theory: A User's Guide* (2nd ed.). Erlbaum.
- Cowan, N. (2001). The magical number 4 in short-term memory. *Behavioral and Brain Sciences*, 24(1), 87–114.
- Sweller, J. (1988). Cognitive load during problem solving. *Cognitive Science*, 12(2), 257–285.
- Hart, S. G., & Staveland, L. E. (1988). Development of NASA-TLX. In *Human Mental Workload* (pp. 139–183). North-Holland.
- Miller, G. A. (1956). The magical number seven, plus or minus two. *Psychological Review*, 63(2), 81–97.
- Baddeley, A. D., & Hitch, G. (1974). Working memory. In *Psychology of Learning and Motivation* (Vol. 8, pp. 47–89). Academic Press.
- Cleveland, W. S., & McGill, R. (1984). Graphical perception. *Journal of the American Statistical Association*, 79(387), 531–554.
- Hollands, J. G., & Dyre, B. P. (2000). Bias in proportion judgments: The cyclical power model. *Psychological Review*, 107(3), 500–524.
- Rensink, R. A., O'Regan, J. K., & Clark, J. J. (1997). To see or not to see. *Psychological Science*, 8(5), 368–373.
- Simons, D. J., & Chabris, C. F. (1999). Gorillas in our midst. *Perception*, 28(9), 1059–1074.
- Strayer, D. L., & Johnston, W. A. (2001). Driven to distraction: Dual-task studies of simulated driving and conversing on a cellular telephone. *Psychological Science*, 12(6), 462–466.
- Wolfe, J. M., Horowitz, T. S., & Kenner, N. M. (2005). Rare items often missed in visual searches. *Nature*, 435, 439–440.
- Endsley, M. R. (1995). Toward a theory of situation awareness in dynamic systems. *Human Factors*, 37(1), 32–64.
