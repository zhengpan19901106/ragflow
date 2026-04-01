#!/bin/bash

# Git 同步脚本

echo "=== Git 同步脚本 ==="

# 检查当前分支
current_branch=$(git branch --show-current)
if [ -z "$current_branch" ]; then
    echo "错误: 当前不在任何分支上，请先切换到一个分支"
    exit 1
fi

echo "当前分支: $current_branch"

echo "\n正在从远程主分支拉取更新..."
if ! git fetch origin main; then
    echo "获取更新失败，请检查网络连接和远程仓库状态"
    exit 1
fi

echo "正在合并主分支更新..."
if ! git merge origin/main; then
    echo "合并失败，可能存在冲突，需要手动解决"
    exit 1
fi

echo "\n正在推送到远程仓库..."
if ! git push origin $current_branch; then
    echo "推送失败，请检查网络连接和远程仓库权限"
    exit 1
fi

echo "\n=== 同步完成 ==="
