# Git 推送脚本（PowerShell 版本）

Write-Host "=== Git 推送脚本 ==="

# 检查当前分支
$current_branch = git branch --show-current
if (-not $current_branch) {
    Write-Host "错误: 当前不在任何分支上，请先切换到一个分支" -ForegroundColor Red
    exit 1
}

Write-Host "当前分支: $current_branch"
Write-Host "正在检查修改..."

git status

# 检查是否有修改
$status_output = git status --porcelain
if (-not $status_output) {
    Write-Host "警告: 没有检测到修改，是否继续？(Y/N)" -ForegroundColor Yellow
    $response = Read-Host
    if ($response -ne "Y" -and $response -ne "y") {
        Write-Host "操作取消" -ForegroundColor Cyan
        exit 0
    }
}

Write-Host "`n请输入提交信息:"
$commit_msg = Read-Host

if (-not $commit_msg) {
    Write-Host "错误: 提交信息不能为空" -ForegroundColor Red
    exit 1
}

Write-Host "`n正在添加修改..."
git add .

Write-Host "正在提交..."
try {
    git commit -m "$commit_msg"
} catch {
    Write-Host "提交失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "正在推送到远程仓库..."
try {
    git push origin $current_branch
} catch {
    Write-Host "推送失败: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "请检查网络连接和远程仓库权限" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n=== 推送完成 ===" -ForegroundColor Green
