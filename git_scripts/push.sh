#!/bin/bash

# Git 推送脚本

echo "=== Git 推送脚本 ==="

# 检查当前分支
current_branch=$(git branch --show-current)
if [ -z "$current_branch" ]; then
    echo "错误: 当前不在任何分支上，请先切换到一个分支"
    exit 1
fi

echo "当前分支: $current_branch"
echo "正在检查修改..."

git status

# 检查是否有修改
status_output=$(git status --porcelain)
if [ -z "$status_output" ]; then
    echo "警告: 没有检测到修改，是否继续？(Y/N)"
    read response
    if [ "$response" != "Y" ] && [ "$response" != "y" ]; then
        echo "操作取消"
        exit 0
    fi
fi

echo "\n请输入提交信息:"
read commit_msg

if [ -z "$commit_msg" ]; then
    echo "错误: 提交信息不能为空"
    exit 1
fi

echo "\n正在添加修改..."
git add .

echo "正在提交..."
if ! git commit -m "$commit_msg"; then
    echo "提交失败，请检查错误信息"
    exit 1
fi

echo "正在推送到远程仓库..."
if ! git push origin $current_branch; then
    echo "推送失败，请检查网络连接和远程仓库权限"
    exit 1
fi

echo "\n=== 推送完成 ==="

