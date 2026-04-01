# Git 拉取脚本（PowerShell 版本）

Write-Host "=== Git 拉取脚本 ==="

# 检查当前分支
$current_branch = git branch --show-current
if (-not $current_branch) {
    Write-Host "错误: 当前不在任何分支上，请先切换到一个分支" -ForegroundColor Red
    exit 1
}

Write-Host "当前分支: $current_branch"
Write-Host "正在从远程仓库拉取更新..."

try {
    git pull origin $current_branch
} catch {
    Write-Host "拉取失败: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "请检查网络连接和远程仓库状态" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n=== 拉取完成 ===" -ForegroundColor Green
