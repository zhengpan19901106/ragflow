#!/bin/bash

# Git 推送脚本

echo "=== Git 推送脚本 ==="
echo "当前分支: $(git branch --show-current)"
echo "正在检查修改..."

git status

echo "\n请输入提交信息:"
read commit_msg

echo "\n正在添加修改..."
git add .

echo "正在提交..."
git commit -m "$commit_msg"

echo "正在推送到远程仓库..."
git push origin $(git branch --show-current)

echo "\n=== 推送完成 ==="
