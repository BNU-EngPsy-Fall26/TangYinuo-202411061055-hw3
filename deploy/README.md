# 部署到 GitHub Pages（脚本说明）

目标：把本目录作为仓库根，推到课程组织下的公开仓库 `TangYinuo-202411061055-hw3`，并开启 GitHub Pages。脚本**不会**写入任何密钥，只用 `config.js` 里已经公开的项目码。

## 前置条件

1. 已安装 Git，且设置过身份：
   ```bash
   git config --global user.name "汤一诺"
   git config --global user.email "你的 GitHub 邮箱"
   ```
2. 推荐安装 GitHub CLI（可选，但能一键建仓 + 开 Pages）：
   ```powershell
   winget install GitHub.cli
   gh auth login
   ```
   没有 `gh` 也能用：脚本会打印手动建仓与 push 的步骤。

## 先干跑一遍（不改任何东西）

Windows PowerShell：
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1 -DryRun
```
或双击 `deploy\push.bat --dry-run`。

Git Bash / macOS：
```bash
bash deploy/deploy.sh --dry-run
```

干跑会列出：初始化、改 README 链接、commit、建仓/push、开 Pages 五步，不执行。

## 正式部署

Windows：
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1
```
如果还没配置 Git 身份，可以一次性传入（只写入本仓库的 `.git/config`，不改全局）：
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1 -GitName "汤一诺" -GitEmail "你的 GitHub 邮箱"
```
Git Bash：
```bash
bash deploy/deploy.sh
# 或
GIT_NAME="汤一诺" GIT_EMAIL="你的 GitHub 邮箱" bash deploy/deploy.sh
```

默认目标：`BNU-EngPsy-Fall26/TangYinuo-202411061055-hw3`，分支 `main`，Pages URL：
`https://bnu-engpsy-fall26.github.io/TangYinuo-202411061055-hw3/`

换仓库名/组织：
```powershell
... -RepoName my-agent -Org BNU-EngPsy-Fall26
```
```bash
bash deploy/deploy.sh --repo my-agent --org BNU-EngPsy-Fall26
```

只推到已有仓库、不开 Pages：加 `-SkipPages` / `--skip-pages`。

## 脚本做了什么

1. 检查 `index.html`、`config.js`、`agent.js`、`chat.js`、`tests.js`、`eval.html`、`README.md` 都在；
2. 没有 `.git` 就 `git init`，分支设为 `main`；
3. 检查 `git user.name/user.email`（没设会直接报错，不猜你的邮箱）；
4. 把 README 首行的 `DEPLOY_URL_PLACEHOLDER` 占位标记替换成实际 Pages URL；
5. `git add -A`，有变化就 commit；
6. 有 `gh` 且已登录：仓库不存在就 `gh repo create --public --source=. --remote=origin --push`；存在就 `git push -u origin main`；
7. 用 `gh api` 开启 Pages（`main` / root）；已开启则跳过；
8. 没 `gh`：打印手动三步（建公开仓库、加 remote/push、Settings → Pages）。

## 手动部署（没有 gh 时）

1. 在 GitHub 组织下新建 **Public** 仓库 `TangYinuo-202411061055-hw3`（不要勾选 README，避免冲突）。
2. 在本目录执行：
   ```bash
   git remote add origin https://github.com/BNU-EngPsy-Fall26/TangYinuo-202411061055-hw3.git
   git push -u origin main
   ```
3. 仓库 Settings → Pages → Source：Deploy from a branch → `main` / `(root)` → Save。
4. 等 1–2 分钟，打开 `https://bnu-engpsy-fall26.github.io/TangYinuo-202411061055-hw3/`；改完代码要 `Ctrl+F5` 强刷。

## 常见问题

- **`git identity is not set`**：按上面的 `git config --global` 设好再跑。
- **`gh: not logged in`**：`gh auth login`，选 GitHub.com → HTTPS → 浏览器登录。
- **push 443 超时 / CONNECT tunnel failed**：换网络或开代理；Git 代理可用 `git config --global http.proxy http://127.0.0.1:7890`（按实际端口）。
- **`non-fast-forward`**：远端已有提交；先 `git pull origin main --rebase`，再 push（不要直接 force）。
- **Pages 404**：确认仓库是 Public、Pages Source 是 `main / (root)`、根目录有 `index.html`；首次构建要等 1–2 分钟。
- **页面能开但对话报错**：检查 `config.js` 的 `PROJECT` 是否为 `2FMA7W`、网络是否可达 `attention-lab-production.up.railway.app`；错误会在页面红色气泡里显示原因。

## 注意

- 不要在任何文件里写下载密钥、API key；前端只需要公开的 6 位项目码。
- 部署前先跑 `node tools/test_retrieval.js` 和 `node --check agent.js`，确认没有改坏。
- `.gitignore` 已排除 `.playwright-cli/`、`__pycache__/`、`*.zip`、`course_w1_04.txt` 等临时文件；`eval/` 与 `docs/screenshots/` 会一起提交，作为评测证据。
