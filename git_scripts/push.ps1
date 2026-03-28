# Git 推送脚本（PowerShell 版本）

Write-Host "=== Git 推送脚本 ==="
Write-Host "当前分支: $(git branch --show-current)"
Write-Host "正在检查修改..."

git status

Write-Host "`n请输入提交信息:"
$commit_msg = Read-Host

Write-Host "`n正在添加修改..."
git add .

Write-Host "正在提交..."
git commit -m "$commit_msg"

Write-Host "正在推送到远程仓库..."
git push origin $(git branch --show-current)

Write-Host "`n=== 推送完成 ==="
