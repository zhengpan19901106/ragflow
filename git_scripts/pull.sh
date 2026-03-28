#!/bin/bash

# Git 拉取脚本

echo "=== Git 拉取脚本 ==="
echo "当前分支: $(git branch --show-current)"
echo "正在从远程仓库拉取更新..."

git pull origin $(git branch --show-current)

echo "\n=== 拉取完成 ==="
