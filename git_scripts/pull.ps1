# Git 拉取脚本（PowerShell 版本）

Write-Host "=== Git 拉取脚本 ==="
Write-Host "当前分支: $(git branch --show-current)"
Write-Host "正在从远程仓库拉取更新..."

git pull origin $(git branch --show-current)

Write-Host "`n=== 拉取完成 ==="
