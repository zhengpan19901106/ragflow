#!/bin/bash

# Git 拉取脚本

echo "=== Git 拉取脚本 ==="

# 检查当前分支
current_branch=$(git branch --show-current)
if [ -z "$current_branch" ]; then
    echo "错误: 当前不在任何分支上，请先切换到一个分支"
    exit 1
fi

echo "当前分支: $current_branch"
echo "正在从远程仓库拉取更新..."

if ! git pull origin $current_branch; then
    echo "拉取失败，请检查网络连接和远程仓库状态"
    exit 1
fi

echo "\n=== 拉取完成 ==="
