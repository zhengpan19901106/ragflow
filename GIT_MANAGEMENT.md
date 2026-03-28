# RAGFlow Git 管理指南

## 仓库信息

- **远程仓库**: `https://github.com/zhengpan19901106/ragflow`
- **本地目录**: `d:\RAG\ragflow`
- **当前版本**: v0.24.0

## 一、初始化配置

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

## 二、Git 管理脚本

### 脚本目录

所有 Git 管理脚本位于 `git_scripts/` 目录下：

| 脚本名称 | 功能 | 适用系统 |
|---------|------|----------|
| `push.sh` | 推送代码到远程仓库 | Linux/Mac |
| `pull.sh` | 从远程仓库拉取代码 | Linux/Mac |
| `sync.sh` | 同步主分支更新 | Linux/Mac |
| `push.ps1` | 推送代码到远程仓库 | Windows |
| `pull.ps1` | 从远程仓库拉取代码 | Windows |
| `sync.ps1` | 同步主分支更新 | Windows |

### 使用方法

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

## 三、日常开发工作流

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

## 四、忽略文件管理

### 已配置的忽略项

当前 `.gitignore` 文件已配置以下忽略规则：

- **日志文件**: `logs/`, `*.log`, `docker/ragflow-logs/`
- **环境配置**: `.env`, `.env.*`, `.venv/`
- **数据文件**: `docker/data/`, `docker/oceanbase/`
- **Python**: `__pycache__/`, `*.egg-info/`
- **Node**: `node_modules/`, `.next/`, `dist/`
- **IDE**: `.idea/`, `.vscode/`
- **依赖**: `huggingface.co/`, `nltk_data/`

### 验证忽略规则

```bash
# 查看被忽略的文件
git status --ignored
```

## 五、分支策略

推荐的分支结构：

```
main (主分支，稳定版本)
  │
  ├── feature/xxx (功能分支)
  ├── bugfix/xxx (修复分支)
  └── docs/xxx (文档分支)
```

## 六、常见问题处理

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

## 七、使用建议

1. **定期同步**：每天开始工作前执行 `sync` 脚本
2. **频繁提交**：小功能完成后及时提交
3. **分支管理**：不同功能使用不同分支
4. **提交信息**：使用清晰的提交信息格式
5. **忽略文件**：确保日志和配置文件不被提交

## 八、命令速查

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
