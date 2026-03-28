# RAGFlow Git 管理指南

## 仓库信息

- **远程仓库**: `https://github.com/zhengpan19901106/ragflow`
- **本地目录**: `d:\RAG\ragflow`
- **当前版本**: v0.24.0

## 一、配置文件管理

### 1. 配置文件结构

所有配置文件管理相关文件位于 `git_scripts/config/` 目录下：

```
git_scripts/config/
├── README.md                # 配置管理说明文档
├── env/                     # 环境变量配置
│   └── .env.template        # 环境变量模板
├── ide/                     # IDE 配置模板
│   └── vscode.template.json # VS Code 配置模板
└── scripts/                 # 配置管理脚本
    ├── setup_config.ps1     # Windows 配置脚本
    └── setup_config.sh      # Linux/Mac 配置脚本
```

### 2. 使用方法

#### Windows (PowerShell)

```powershell
# 运行配置脚本
.git_scripts\config\scripts\setup_config.ps1

# 手动复制模板
Copy-Item .git_scripts\config\env\.env.template .\.env
```

#### Linux/Mac (Bash)

```bash
# 赋予执行权限
chmod +x git_scripts/config/scripts/setup_config.sh

# 运行配置脚本
git_scripts/config/scripts/setup_config.sh

# 手动复制模板
cp git_scripts/config/env/.env.template .env
```

### 3. 配置管理策略

1. **模板文件**：所有配置文件都提供模板，命名为 `*.template`，纳入版本控制
2. **本地配置**：本地实际使用的配置文件，根据模板创建，不纳入版本控制
3. **敏感信息**：密码、API 密钥等敏感信息放在本地配置文件中，不要提交到版本控制
4. **统一管理**：所有配置相关文件都集中在 `git_scripts/config/` 目录下，便于统一管理
5. **跨平台支持**：提供 Windows (PowerShell) 和 Linux/Mac (Bash) 版本的配置脚本

### 4. 配置文件说明

| 配置文件 | 用途 | 管理方式 |
|---------|------|----------|
| `.env` | 环境变量配置 | 本地文件，Git 忽略 |
| `.vscode/launch.json` | VS Code 启动配置 | 本地文件，Git 忽略 |
| `git_scripts/config/env/.env.template` | 环境变量模板 | 版本控制 |
| `git_scripts/config/ide/vscode.template.json` | VS Code 配置模板 | 版本控制 |
| `git_scripts/config/scripts/setup_config.ps1` | Windows 配置脚本 | 版本控制 |
| `git_scripts/config/scripts/setup_config.sh` | Linux/Mac 配置脚本 | 版本控制 |

### 5. 配置更新流程

1. **更新模板**：当需要修改配置结构时，更新 `*.template` 文件
2. **同步本地**：运行配置脚本更新本地配置文件
3. **验证配置**：确保本地配置文件正确无误
4. **提交变更**：只提交模板文件的变更，不提交本地配置文件

## 二、初始化配置

### 1. 配置 Git 用户信息

```bash
# 全局配置
git config --global user.name "您的用户名"
git config --global user.email "您的邮箱@example.com"

# 验证配置
git config --list
```

### 2. 远程仓库设置

仓库已配置为指向 `https://github.com/zhengpan19901106/ragflow`

```bash
# 查看远程仓库
git remote -v
```

## 三、Git 管理脚本

### 1. 脚本目录

所有 Git 管理脚本位于 `git_scripts/` 目录下：

| 脚本名称 | 功能 | 适用系统 |
|---------|------|----------|
| `push.sh` | 推送代码到远程仓库 | Linux/Mac |
| `pull.sh` | 从远程仓库拉取代码 | Linux/Mac |
| `sync.sh` | 同步主分支更新 | Linux/Mac |
| `push.ps1` | 推送代码到远程仓库 | Windows |
| `pull.ps1` | 从远程仓库拉取代码 | Windows |
| `sync.ps1` | 同步主分支更新 | Windows |

### 2. 使用方法

#### Windows (PowerShell)

```powershell
# 推送代码
.git_scripts\push.ps1

# 拉取代码
.git_scripts\pull.ps1

# 同步主分支更新
.git_scripts\sync.ps1
```

#### Linux/Mac (Bash)

```bash
# 赋予执行权限
chmod +x git_scripts/*.sh

# 推送代码
git_scripts/push.sh

# 拉取代码
git_scripts/pull.sh

# 同步主分支更新
git_scripts/sync.sh
```

## 四、日常开发工作流

### 1. 开始新功能

```bash
# 创建并切换到功能分支
git checkout -b feature/xxx

# 开发完成后提交
git add <修改的文件>
git commit -m "feat: 添加 xxx 功能"
git push -u origin feature/xxx
```

### 2. 修复 bug

```bash
# 创建并切换到修复分支
git checkout -b bugfix/xxx

# 修复完成后提交
git add <修改的文件>
git commit -m "fix: 修复 xxx 问题"
git push -u origin bugfix/xxx
```

### 3. 同步更新

```bash
# 从远程主分支拉取更新
git fetch origin main
git merge origin/main

# 推送到远程仓库
git push origin <当前分支>
```

### 4. 查看状态

```bash
# 查看当前状态
git status

# 查看提交历史
git log --oneline -10

# 查看分支
git branch -a
```

## 五、忽略文件管理

### 1. 已配置的忽略项

当前 `.gitignore` 文件已配置以下忽略规则：

- **日志文件**: `logs/`, `*.log`, `docker/ragflow-logs/`
- **环境配置**: `.env`, `.env.*`, `.venv/`
- **数据文件**: `docker/data/`, `docker/oceanbase/`
- **Python**: `__pycache__/`, `*.egg-info/`
- **Node**: `node_modules/`, `.next/`, `dist/`
- **IDE**: `.idea/`, `.vscode/`
- **依赖**: `huggingface.co/`, `nltk_data/`

### 2. 验证忽略规则

```bash
# 查看被忽略的文件
git status --ignored
```

## 六、分支策略

推荐的分支结构：

```
main (主分支，稳定版本)
  │
  ├── feature/xxx (功能分支)
  ├── bugfix/xxx (修复分支)
  └── docs/xxx (文档分支)
```

## 七、常见问题处理

### 1. 分离头指针状态

```bash
# 从分离头指针创建新分支
git checkout -b <新分支名>
```

### 2. 冲突解决

当合并时出现冲突：
1. 手动编辑冲突文件
2. 标记冲突已解决：`git add <冲突文件>`
3. 完成合并：`git commit`

### 3. 撤销修改

```bash
# 撤销未暂存的修改
git checkout -- <文件名>

# 撤销暂存的修改
git reset HEAD <文件名>
```

## 八、使用建议

1. **定期同步**：每天开始工作前执行 `sync` 脚本
2. **频繁提交**：小功能完成后及时提交
3. **分支管理**：不同功能使用不同分支
4. **提交信息**：使用清晰的提交信息格式
5. **忽略文件**：确保日志和配置文件不被提交

## 九、命令速查

| 命令 | 功能 |
|------|------|
| `git status` | 查看状态 |
| `git add .` | 添加所有修改 |
| `git commit -m "msg"` | 提交修改 |
| `git push` | 推送代码 |
| `git pull` | 拉取代码 |
| `git branch` | 查看分支 |
| `git checkout <branch>` | 切换分支 |
| `git merge <branch>` | 合并分支 |
| `git log` | 查看历史 |
| `git remote -v` | 查看远程仓库 |

---

**最后更新时间**: 2026-03-28
