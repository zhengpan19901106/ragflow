#!/bin/bash

# 配置文件管理脚本

echo "=== 配置文件管理脚本 ==="

# 创建目录结构
echo "正在创建配置目录结构..."
mkdir -p "$(dirname "$0")/../../.vscode" 2>/dev/null

# 复制环境变量配置
echo "\n正在复制环境变量配置..."
if [ ! -f "$(dirname "$0")/../../.env" ]; then
    cp "$(dirname "$0")/../env/.env.template" "$(dirname "$0")/../../.env"
    echo "已创建 .env 文件，请根据实际环境修改配置"
else
    echo ".env 文件已存在，跳过复制"
fi

# 复制 VS Code 配置
echo "\n正在复制 VS Code 配置..."
if [ ! -f "$(dirname "$0")/../../.vscode/launch.json" ]; then
    cp "$(dirname "$0")/../ide/vscode.template.json" "$(dirname "$0")/../../.vscode/launch.json"
    echo "已创建 VS Code 启动配置"
else
    echo "VS Code 启动配置已存在，跳过复制"
fi

echo "\n=== 配置文件设置完成 ==="
echo "请根据实际环境修改 .env 文件中的配置项"
