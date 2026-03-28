# Git 同步脚本（PowerShell 版本）

Write-Host "=== Git 同步脚本 ==="
Write-Host "当前分支: $(git branch --show-current)"

$current_branch = git branch --show-current

Write-Host "`n正在从远程主分支拉取更新..."
git fetch origin main
Write-Host "正在合并主分支更新..."
git merge origin/main

Write-Host "`n正在推送到远程仓库..."
git push origin $current_branch

Write-Host "`n=== 同步完成 ==="
