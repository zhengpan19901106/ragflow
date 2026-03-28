#!/bin/bash

# Git 同步脚本（从主分支拉取并合并）

echo "=== Git 同步脚本 ==="
echo "当前分支: $(git branch --show-current)"

current_branch=$(git branch --show-current)

echo "\n正在从远程主分支拉取更新..."
git fetch origin main
echo "正在合并主分支更新..."
git merge origin/main

echo "\n正在推送到远程仓库..."
git push origin $current_branch

echo "\n=== 同步完成 ==="
