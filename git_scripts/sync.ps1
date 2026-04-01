# Git 同步脚本（PowerShell 版本）

Write-Host "=== Git 同步脚本 ==="

# 检查当前分支
$current_branch = git branch --show-current
if (-not $current_branch) {
    Write-Host "错误: 当前不在任何分支上，请先切换到一个分支" -ForegroundColor Red
    exit 1
}

Write-Host "当前分支: $current_branch"

Write-Host "`n正在从远程主分支拉取更新..."
try {
    git fetch origin main
} catch {
    Write-Host "获取更新失败: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "请检查网络连接和远程仓库状态" -ForegroundColor Yellow
    exit 1
}

Write-Host "正在合并主分支更新..."
try {
    git merge origin/main
} catch {
    Write-Host "合并失败: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "可能存在冲突，需要手动解决" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n正在推送到远程仓库..."
try {
    git push origin $current_branch
} catch {
    Write-Host "推送失败: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "请检查网络连接和远程仓库权限" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n=== 同步完成 ===" -ForegroundColor Green
